locals {
  # Terraform module and the associated app version are tightly coupled for compatibility. 
  # Specified 'image_version' corresponds to a tested combination of Terraform and app release.
  # Avoid manually changing the 'image_version' unless you have explicit instructions to do so.
  image_version_console   = "v10.01.000"
  image_version_agent     = "v10.01.000"
  ecr_account             = coalesce(var.ecr_account, local.is_gov ? "822167061992" : "564477214187")
  console_image_url       = "${local.ecr_account}.dkr.ecr.${local.aws_region}.amazonaws.com/cloudstoragesecurity/console:${local.image_version_console}"
  agent_image_url         = "${local.ecr_account}.dkr.ecr.<region>.amazonaws.com/cloudstoragesecurity/agent:${local.image_version_agent}"
  application_id          = aws_appconfig_application.agent.id
  account_id              = coalesce(var.aws_account, data.aws_caller_identity.current.account_id)
  aws_region              = data.aws_region.current.id
  log_retention_in_days   = var.set_log_group_retention_policy ? var.log_retention_days : 0
  is_gov                  = data.aws_partition.current.partition == "aws-us-gov"
  console_url             = "${var.configure_load_balancer && var.existing_target_group_arn == null}" ? "https://${aws_lb.main[0].dns_name}" : "https://${local.account_id}-${local.application_id}.cloudstoragesecapp.com"
  use_proxy               = var.proxy_host != null
  create_custom_event_bus = var.eventbridge_notifications_enabled && var.eventbridge_notifications_bus_name != "default"
  use_dynamo_cmk          = var.dynamo_cmk_key_arn != null
  use_sns_cmk             = var.sns_cmk_key_arn != null
  use_sqs_cmk             = var.sqs_cmk_key_arn != null
  use_s3_cmk              = var.s3_cmk_key_arn != null
  use_lb_subnets          = var.lb_subnet_a_id != null && var.lb_subnet_b_id != null
  ebs_volume_encryption_kms_key = var.ebs_volume_encryption && var.ebs_volume_encryption_kms_key_id != "default" ? var.ebs_volume_encryption_kms_key_id : null
  # When the S3 CMK is a multi-region key, the agents may be running in a different
  # region than the supplied ARN; grant access to every replica by adding a
  # region-wildcarded ARN alongside the original.
  s3_cmk_arn_parts  = local.use_s3_cmk ? split(":", var.s3_cmk_key_arn) : []
  s3_cmk_is_mrk_arn = try(
    length(local.s3_cmk_arn_parts) == 6 && local.s3_cmk_arn_parts[0] == "arn" && local.s3_cmk_arn_parts[2] == "kms" && startswith(local.s3_cmk_arn_parts[5], "key/mrk-"),
    false
  )
  s3_cmk_mrk_wildcard_arn = local.s3_cmk_is_mrk_arn ? "arn:${local.s3_cmk_arn_parts[1]}:kms:*:${local.s3_cmk_arn_parts[4]}:${local.s3_cmk_arn_parts[5]}" : null
  custom_key_list = concat(compact([
    var.dynamo_cmk_key_arn,
    var.sns_cmk_key_arn,
    var.sqs_cmk_key_arn,
    var.s3_cmk_key_arn,
    local.s3_cmk_mrk_wildcard_arn,
    local.ebs_volume_encryption_kms_key
  ]), var.sns_cmk_keys_arn, var.sqs_cmk_keys_arn)
  application_tag_key           = (join("-", ["${var.service_name}", "${local.application_id}"]))
  create_event_bridge_role      = var.event_bridge_role_name == null
  event_bridge_role_name        = coalesce(var.event_bridge_role_name, "${var.service_name}EventBridgeRole-${local.application_id}")
  ecs_service_name              = "${var.service_name}ConsoleService-${local.application_id}"
  cross_account_role_name       = "${var.service_name}RemoteRole-${local.application_id}"
  cross_account_policy_name     = "${var.service_name}RemotePolicy-${local.application_id}"
  cross_account_ec2_policy_name = "${var.service_name}EC2RemotePolicy-${local.application_id}"
  organizations_role_name       = "${var.organizations_role_prefix}${local.application_id}"
  organizations_policy_name     = "${var.organizations_policy_prefix}${local.application_id}"
  ssm_path_prefix               = "${var.parameter_prefix}-${local.application_id}"
  application_bucket_name       = "${var.application_bucket_prefix}-${local.application_id}"
  product_name = lookup(
    {
      "AV"    = "Antivirus"
      "DC"    = "Data Classification"
      "S3"    = "Malware protection for Amazon S3"
      "MFT"   = "Antivirus for Managed File Transfers"
      "DLP"   = "Data Loss Prevention (DLP) for Amazon S3 & EC2"
      "EFS"   = "Malware protection for EFS"
      "GenAi" = "GenAI Secure Malware protection & Data Loss Prevention (DLP)"
    },
    var.product_listing,
    "Antivirus"
  )
  product_mode = lookup(
    {
      "S3"    = "Both"
      "MFT"   = "Both"
      "DLP"   = "Both"
      "EFS"   = "Both"
      "GenAi" = "Both"
    },
    var.product_listing,
    var.product_mode
  )
  api_agent_scanning_engine = (
    var.api_agent_scanning_engine == "Default" ? "Unknown" :
    var.api_agent_scanning_engine == "All" ? "ClamAV, Sophos, Bitdefender" :
    var.api_agent_scanning_engine
  )
  api_agent_multi_engine_scanning_mode = var.api_agent_scanning_engine == "All" ? "All" : "Disabled"
  enable_sso                           = var.sso_provider_name != null && var.sso_metadata_url != null
  sso_domain_prefix                    = "css-${local.account_id}-${local.application_id}"
  # Changes when an API Agent value the Console applies in IaC mode changes, so the Console task is replaced
  # and applies it on boot. The Console task definition depends_on the SSM parameters, so it changes only after
  # they are written.
  api_agent_settings_fingerprint = var.api_agent_deploy && var.api_agent_settings_managed_by == "IaC" ? sha256(jsonencode({
    api_agent_settings_managed_by      = var.api_agent_settings_managed_by
    api_agent_min_agents               = var.api_agent_min_agents
    api_agent_max_agents               = var.api_agent_max_agents
    api_agent_cpu                      = var.api_agent_cpu
    api_agent_memory                   = var.api_agent_memory
    api_agent_disk_size                = var.api_agent_disk_size
    api_agent_max_scanning_concurrency = var.api_agent_max_scanning_concurrency
    api_agent_reject_when_at_capacity  = var.api_agent_reject_when_at_capacity
    api_agent_max_queue_wait_seconds   = var.api_agent_max_queue_wait_seconds
    api_agent_inbound_cidr             = var.api_agent_inbound_cidr
    api_agent_ssl_cert_arn             = var.api_agent_ssl_cert_arn
    api_agent_subnets                  = var.api_agent_subnets
    api_agent_lb_subnets               = var.api_agent_lb_subnets
    api_agent_scanning_engine          = var.api_agent_scanning_engine
    api_agent_async_scanning           = var.api_agent_enable_asynchronous_scanning
    api_agent_vpc                      = var.api_agent_vpc
    api_agent_internet_facing_lb       = var.api_agent_internet_facing_lb
  })) : "Console"
}
