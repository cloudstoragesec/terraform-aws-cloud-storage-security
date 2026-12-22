variable "vpc" {
  description = "The VPC in which to place the user facing Console"
}

variable "cidr" {
  type        = list(string)
  description = "The CIDR blocks which are allowed access to the CSS Console (e.g. 0.0.0.0/0 for open access)"
}

variable "subnet_a_id" {
  description = "A subnet ID within the VPC that may be used for ECS tasks for this deployment"
}

variable "subnet_b_id" {
  description = "A second subnet ID within the VPC that may be used for ECS tasks for this deployment. We recommend choosing subnets in different availability zones"
}

variable "email" {
  description = "The email address to be used for the initial admin account created for the CSS Console"
}

variable "initial_password" {
  description = <<EOF
    Optional permanent password to set for the initial admin account on first deployment.
    Must satisfy the Cognito password policy (min 12 chars, upper, lower, number, symbol).
    When set, the user will NOT be forced to change their password on first login.
    When left as null (default), Cognito sends a temporary password via email and forces a change on first login.
    NOTE: This value is sensitive. Store it in a secrets manager or use -var flags rather than committing it.
  EOF
  type        = string
  default     = null
  sensitive   = true
}

# ---------------------------------------------------------------------------------------------------------------------
# OPTIONAL PARAMETERS
# These parameters have reasonable defaults.
# ---------------------------------------------------------------------------------------------------------------------

variable "cpu" {
  description = "The CPU for the CSS Console"
  type        = string
  default     = "512"
}

variable "memory" {
  description = "The Memory for the CSS Console"
  type        = string
  default     = "1024"
}

variable "aws_account" {
  description = "The AWS account number where resources are being deployed. Defaults to the effective Account ID in which Terraform is authorized if not set."
  default     = null
}

variable "username" {
  description = "The username to be used for the initial user created for accessing the CSS Console"
  type        = string
  default     = "admin"
}

variable "buckets_to_protect" {
  description = <<EOF
    Enter any pre-existing buckets that you would like to automatically enable event-based protection on.
    Bucket names must be separated by commas (e.g. bucket1,bucket2,bucket3). Protected buckets can be managed after deployment in the CSS Console.
  EOF
  type        = string
  default     = ""
}

variable "configure_load_balancer" {
  description = "Whether the Console should be deployed behind a load balancer. Recommended if deploying the Console in private subnets."
  type        = bool
  default     = false
}

variable "existing_target_group_arn" {
  description = <<EOF
    If you are using your own AWS load balancer, provide the Target Group ARN that the Console service should register with. 
    If configured, 'configure_load_balancer' must be 'true', and 'trusted_load_balancer_network' must be specified.
  EOF
  type        = string
  default     = null
}

variable "lb_cert_arn" {
  description = "The certificate arn to use for the load balancer. Required if `configure_load_balancer` is true"
  type        = string
  default     = null
}

variable "trusted_load_balancer_network" {
  description = <<EOF
    If you are using your own load balancer or other appliance to forward traffic to the Console, 
    enter the trusted IP address range (CIDR notation) that will be routing traffic to the Console. 
    Leave blank if you are not supplying your own load balancer.
  EOF
  type        = string
  default     = ""
}

variable "lb_subnet_a_id" {
  description = <<EOF
    A subnet in your VPC in which the Load Balancer can be placed. Ensure this subnet allows outbound internet traffic.
    ** Leave blank to use same subnet as Console. If specified, must be in same AZ as Console subnet. **
  EOF
  type        = string
  default     = null
}

variable "lb_subnet_b_id" {
  description = <<EOF
    A subnet in your VPC in which the Load Balancer can be placed. Ensure this subnet allows outbound internet traffic.
    **Subnet B must be different from Subnet A and should be in a different Availability Zones. Leave blank to use same subnet as Console.
    If specified, must be in same AZ as Console subnet. **
  EOF
  type        = string
  default     = null
}

variable "internal_lb" {
  description = "If true, the load balancer will be internal. internet facing otherwise"
  type        = bool
  default     = false
}

variable "min_running_agents" {
  description = <<EOF
  Initial default minimum number of running scan agents per region
  This value represents the initial setting upon deployment and can be modified via the console's UI after the initial deployment using Terraform.
  EOF
  type        = number
  default     = 1
}

variable "max_running_agents" {
  description = <<EOF
  Default maximum number of running scan agents per region.
  This value represents the initial setting upon deployment and can be modified via the console's UI after the initial deployment using Terraform.
  EOF
  type        = number
  default     = 12
}

variable "enable_large_file_scanning" {
  description = <<EOF
  Set to true if you would like to have EC2 instances launched to scan files too large to be scanned by the normal agent
  This value represents the initial setting upon deployment and can be modified via the console's UI after the initial deployment using Terraform.
  EOF
  type        = bool
  default     = false
}

variable "large_file_disk_size_gb" {
  description = <<EOF
    Choose a larger disk size (between 20 - 16,300 GB) to enable scanning larger files, up to 5 GB fewer than the total disk size. 
    This only applies when using the Sophos and/or CSS Premium scanning engines with EC2 large file scanning enabled.
    This value represents the initial setting upon deployment and can be modified via the console's UI after the initial deployment using Terraform.
  EOF
  type        = number
  default     = 2000
}

variable "ebs_volume_encryption" {
  description = <<EOF
    Enable EBS Volume Encryption
  EOF
  type        = bool
  default     = false
}

variable "ebs_volume_encryption_kms_key_id" {
  description = <<EOF
    Enter an optional custom KMS Key ARN to use for EBS encryption; otherwise, the default AWS-managed key will be applied
  EOF
  type        = string
  default     = "default"
}

variable "agent_scanning_engine" {
  description = <<EOF
    The initial scanning engine to use. CSS Secure is included with no additional charges.
    Premium engines incur an additional licensing charge per GB (see Marketplace listing for pricing)
    Valid values: `ClamAV`, `Sophos`, `Bitdefender`
    This value represents the initial setting upon deployment and can be modified via the console's UI after the initial deployment using Terraform.
  EOF
  type        = string
  default     = "ClamAV"
}

variable "multi_engine_scanning_mode" {
  description = <<EOF
    Initial setting for whether or not multiple av engines should be utilized to scan files. If this is enabled, the `agent_scanning_engine` variable must be set to `Sophos` or `Bitdefender`.
    When set to `All`, every file will be scanned by all selected engines. 
    When set to `LargeFiles`, only files larger than 2GB will be scanned with `Sophos` or `CSS Premium`, and 2GB and smaller will be scanned with `CSS Secure`.
    Valid values: `Disabled`, `All`, `LargeFiles`
    This value represents the initial setting upon deployment and can be modified via the console's UI after the initial deployment using Terraform.
  EOF
  type        = string
  default     = "Disabled"
}

variable "large_file_engine" {
  description = <<EOF
    Choose which premium engine to use for scanning files over 2GB. Only applies if Multi-Engine Scanning Mode is 'LargeFiles'. Premium Engine pricing applies.
    Valid values: `Sophos`, `Bitdefender`
  EOF
  type        = string
  default     = "Sophos"
}

variable "info_opt_out" {
  description = <<EOF
    Would you like to opt-out from sending statistics to Cloud Storage Security?
    This is performed via an API call to an AWS Lambda in CSS' AWS Account. No sensitive information is ever sent to CSS.
    This option should only be set to `false` if you are deploying behind a load balancer, as it would prevent us from registering a friendly DNS address for your deployment.
    Without a DNS address, the only way to reach the console would be to get the IP address from ECS each time the console task is restarted.
    Selecting `true` will cause custom DNS registration and trial eligibility checks to not work. Given this, you must use your own Load Balancer to opt-out.
    If you opt-out and still would like a trial, please contact support@cloudstoragesec.com.
  EOF
  type        = bool
  default     = false
}

variable "custom_resource_tags" {
  description = "Map of custom tags to apply to resources. Example: {\"CustomTag_A\" = \"Value A\",\"CustomTag_B\" = \"Value B\"}"
  type        = map(string)
  default     = {}
}

variable "ecr_account" {
  description = <<EOF
    The AWS Account ID which contains the ECR repositories used for the CSS Console and Agent images.
    If customized, you must ensure that you have replicated the appropriate images to repositories in the specified account, 
    and the repository names must be `cloudstoragesecurity/console` and `cloudstoragesecurity/agent`
  EOF
  type        = string
  default     = null
}

variable "dynamo_cmk_key_arn" {
  description = <<EOF
    Optional ARN for the CMK that should be used for the AWS KMS encryption if the key is different from the default KMS-managed DynamoDB key. 
    Cloud Storage Security Console and Agent IAM Roles will be given permission to use this key.
  EOF
  type        = string
  default     = null
}

variable "sns_cmk_key_arn" {
  description = <<EOF
    Optional ARN for the CMK that should be used for the AWS KMS encryption for Notifications SNS topic in the console region. 
    Cloud Storage Security Console and Agent IAM Roles will be given permission to use this key.
    Ensure the key resource policy grants the S3 and EventBridge services permission to decrypt and generate data keys.
  EOF
  type        = string
  default     = null
}

variable "sqs_cmk_key_arn" {
  description = <<EOF
    Optional ARN for the CMK that should be used for the AWS KMS encryption for the SQS Queues in the console region. 
    Cloud Storage Security Console and Agent IAM Roles will be given permission to use this key.
    Ensure the key resource policy grants the SNS service permission to decrypt and generate data keys.
  EOF
  type        = string
  default     = null
}

variable "sns_cmk_keys_arn" {
  description = <<EOT
    Enter an optional list of KMS Key ARNs for encrypting the SNS service for each region you want to protect. 
    Ensure each key resource policy grants the S3 and EventBridge services permission to decrypt and generate data keys.
  EOT
  type        = list(string)
  default     = []
}

variable "sqs_cmk_keys_arn" {
  description = <<EOT
    Enter an optional list of KMS Key ARNs for encrypting the SNS service for each region you want to protect. 
    Ensure each key resource policy grants the SNS service permission to decrypt and generate data keys.
  EOT
  type        = list(string)
  default     = []
}

variable "s3_cmk_key_arn" {
  description = <<EOF
    Optional ARN for the CMK that should be used for the AWS KMS encryption for the S3 Buckets.
    The default AWS-managed key will be applied when this value is not specified.
    Multi-region keys (`mrk-...`) are supported - supply any replica's ARN.
  EOF
  type        = string
  default     = null
}

variable "console_auto_assign_public_ip" {
  description = <<EOF
    Whether a public IP should be assigned to the console.
    If set to false, there will need to be a proxy, nat gateway, or other mechanism in place to allow the Console to reach AWS services.
    You may configure VPC Endpoints for most AWS services we utilize, but a few do not yet support VPC Endpoints. 
    (WARNING: do not set to disabled unless you have configured your AWS VPC in a manner that would still allow access to the console.)
  EOF
  type        = bool
  default     = true
}

variable "agent_auto_assign_public_ip" {
  description = <<EOF
    Should public IPs be assigned to the Agents? 
    (WARNING: do not set to disabled unless you have configured your AWS VPC in a manner that would still allow the agents to reach AWS services over the internet.)
  EOF
  type        = bool
  default     = true
}

variable "allow_access_to_all_kms_keys" {
  description = "Pick true if you would like to give the scanner access to all KMS encrypted buckets"
  type        = bool
  default     = true
}

variable "proxy_host" {
  description = "URL for proxy server"
  type        = string
  default     = null
}

variable "proxy_port" {
  description = "Port for proxy server"
  type        = string
  default     = null
}

variable "proxy_force" {
  description = "Use Proxy For All Requests"
  type        = bool
  default     = false
}

variable "guard_duty_s3_integration_enabled_regions" {
  description = <<EOF
  If you are utilizing GuardDuty S3 Malware scanning, you may enable an integration with CSS. To enable, specify the regions to enable, pipe-delimited. Example: "us-east-1|us-west-2|ca-central-1|eu-west-1"
  EOF
  type        = string
  default     = "DISABLED"
}

variable "guard_duty_s3_malware_result_types" {
  description = <<EOF
  Choose the GuardDuty S3 Malware result types that should be processed.
  Note: Only applicable if `guard_duty_s3_integration_enabled_regions` is not `DISABLED`
  Valid Values: "All Scan Results", "Infected Only"
  EOF
  type        = string
  default     = "All Scan Results"
}

variable "guard_duty_s3_malware_additional_scanning" {
  description = <<EOF
  Choose whether or not you would like perform an additional scan on GuardDuty S3 Malware findings with the CSS engines configured.
  Note: Only applicable if `guard_duty_s3_integration_enabled_regions` is not `DISABLED`
  EOF
  type        = bool
  default     = true
}

variable "retro_scan_on_detected_infection" {
  description = <<EOF
  Choose if you would like CSS to perform a scan on all unscanned files in a bucket when we identify malware in that bucket.
  This is a global setting and applies for any method of scanning files in S3 that we provide.
  EOF
  type        = bool
  default     = false
}

variable "eventbridge_notifications_enabled" {
  description = <<EOF
  If true Proactive Notifications will also be sent to AWS EventBridge
  This value represents the initial setting upon deployment and can be modified via the console's UI after the initial deployment using Terraform.
  EOF
  type        = bool
  default     = false
}

variable "eventbridge_notifications_bus_name" {
  description = <<EOF
  Enter the EventBridge bus name to use for notifications, if desired to be one other than default.
  This value represents the initial setting upon deployment and can be modified via the console's UI after the initial deployment using Terraform.
  EOF
  type        = string
  default     = "default"
}

variable "event_bridge_role_name" {
  description = "Optional Role name for the AWS AWS Event Bridge execution. A default one will be created if not set."
  type        = string
  default     = null
}

variable "service_name" {
  description = <<EOF
    A prefix to place on resources that this Terraform template creates.
    May be overriden if there is an organizational standard for resource name prefixes that needs to be followed.
    values: any string, but should be short to avoid possibly attempting to create resources with names that exceed the max allowed length
  EOF
  type        = string
  default     = "CloudStorageSec"
}

variable "parameter_prefix" {
  description = "Prefix for SSM Parameters"
  type        = string
  default     = "CloudStorageSecConsole"
}

variable "quarantine_bucket_prefix" {
  description = "Prefix for the quarantine bucket"
  type        = string
  default     = "cloudstoragesecquarantine"
}

variable "application_bucket_prefix" {
  description = "Prefix for the main application bucket name"
  type        = string
  default     = "cloudstoragesec"
}

variable "api_request_scaling_policy_prefix" {
  description = "Prefix for the AutoScaling policy for the API Service."
  type        = string
  default     = "ApiServiceRequestScaling"
}

variable "organizations_role_prefix" {
  description = "Prefix for the AWS Organizations Integration Role."
  type        = string
  default     = "CloudStorageSecOrganizationsRole-"
}

variable "organizations_policy_prefix" {
  description = "Prefix for the AWS Organizations Integration Policy."
  type        = string
  default     = "CloudStorageSecOrganizationsPolicy-"
}

variable "set_log_group_retention_policy" {
  description = "Whether we should set a retention policy on CSS created log groups. AWS Landing Zone Accelerator environments must set this to false."
  type        = bool
  default     = true
}

variable "product_mode" {
  description = "Select Whether to have AV, DC or Both enabled by default (these can be changed later in the console as well)"
  type        = string
  default     = "AV"
  validation {
    condition     = contains(["AV", "DC", "Both"], var.product_mode)
    error_message = "product_type must be one of 'AV', 'DC', 'Both'."
  }
}

variable "product_listing" {
  description = "Select which product marketplace listing is subscribed"
  type        = string
  default     = "AV"
  validation {
    condition     = contains(["AV", "DC", "S3", "MFT", "DLP", "EFS", "GenAi", "BYOL"], var.product_listing)
    error_message = "product_type must be one of 'AV', 'DC', 'S3', 'MFT', 'DLP', 'EFS', 'GenAi', BYOL'."
  }
}

variable "sns_topic_policy_override_policy_documents" {
  description = <<EOT
    List of IAM policy documents that are merged together into the default SNS 'Notifications' Topic.
    Passed in via `override_policy_documents` in `aws_iam_policy_document` data source.
    Users should omit definition of the `resources` attribute in statement(s) as the module will
    set resources to target only the 'Notifications' SNS topic.
    https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document#override_policy_documents
  EOT
  type        = list(string)
  default     = []
}

variable "azure_min_running_agents" {
  description = <<EOF
  Initial default minimum number of running scan Azure agents
  This value represents the initial setting upon deployment and can be modified via the console's UI after the initial deployment using Terraform.
  EOF
  type        = number
  default     = 1
}

variable "azure_max_running_agents" {
  description = <<EOF
  Default maximum number of running scan Azure agents.
  This value represents the initial setting upon deployment and can be modified via the console's UI after the initial deployment using Terraform.
  EOF
  type        = number
  default     = 12
}

variable "use_fips_endpoints" {
  description = <<EOF
  Would you like us to use AWS FIPS endpoints?
  EOF
  type        = bool
  default     = false
}

variable "log_retention_days" {
  description = "Number of days to retain logs"
  type        = number
  default     = 7
}

# ---------------------------------------------------------------------------------------------------------------------
# API AGENT PARAMETERS
# These parameters are only required when api_agent_deploy is true.
# ---------------------------------------------------------------------------------------------------------------------

variable "api_agent_deploy" {
  description = "Deploy an API Agent alongside the Console? If true, complete the API Agent configuration variables below."
  type        = bool
  default     = false
}

variable "api_agent_settings_managed_by" {
  description = <<EOF
    (Optional) Who manages the API Agent settings after deployment.
    'Console' (default): change them in the Console.
    'IaC': terraform apply applies the api_agent_* settings to the existing API Agent when the Console restarts.
    api_agent_vpc and api_agent_internet_facing_lb are only used when the API Agent is created, because changing
    them recreates the load balancer. api_agent_allowed_origins is also only used when the API Agent is created.
  EOF
  type        = string
  default     = "Console"
  validation {
    condition     = contains(["Console", "IaC"], var.api_agent_settings_managed_by)
    error_message = "`api_agent_settings_managed_by` must be 'Console' or 'IaC'."
  }
}

variable "api_agent_vpc" {
  description = "The VPC in which to place the API Agent and its load balancer. Required when api_agent_deploy is true."
  type        = string
  default     = null
}

variable "api_agent_subnets" {
  description = "At least 2 subnets in different Availability Zones for the API Agent tasks. Must belong to the api_agent_vpc. Required when api_agent_deploy is true."
  type        = list(string)
  default     = null
}

variable "api_agent_lb_subnets" {
  description = "At least 2 subnets in different Availability Zones for the API Agent load balancer. Must match the AZs of api_agent_subnets. Required when api_agent_deploy is true."
  type        = list(string)
  default     = null
}

variable "api_agent_inbound_cidr" {
  description = "The IP address range (CIDR) allowed to access the API Agent load balancer (e.g. 0.0.0.0/0 for open access). Required when api_agent_deploy is true."
  type        = string
  default     = ""
}

variable "api_agent_ssl_cert_arn" {
  description = "ARN of an existing ACM certificate for the API Agent load balancer. Required when api_agent_deploy is true."
  type        = string
  default     = null
}

variable "api_agent_internet_facing_lb" {
  description = "Should the API Agent load balancer be internet-facing? Set to false for an internal load balancer."
  type        = bool
  default     = true
}

variable "api_agent_allowed_origins" {
  description = "(Optional) Comma-separated list of allowed origins for API Agent CORS (e.g. https://example.com). Leave blank to allow no origins."
  type        = string
  default     = ""
}

variable "api_agent_min_agents" {
  description = "Minimum number of running API Agent tasks. Cannot be greater than api_agent_max_agents."
  type        = number
  default     = 1
}

variable "api_agent_max_agents" {
  description = "Maximum number of running API Agent tasks. Cannot be less than api_agent_min_agents."
  type        = number
  default     = 3
}

variable "api_agent_cpu" {
  description = "The number of CPU units for the API Agent (1024 = 1 vCPU)."
  type        = number
  default     = 1024
}

variable "api_agent_memory" {
  description = "The amount of memory (in MB) for the API Agent (e.g. 3072 = 3 GB)."
  type        = number
  default     = 3072
}

variable "api_agent_disk_size" {
  description = "Disk size (GB) for the API Agent container. Use a larger value (up to 200 GB) to enable scanning of larger files."
  type        = number
  default     = 20
}

variable "api_agent_max_scanning_concurrency" {
  description = "(Optional) Maximum number of files one API Agent scans at the same time. Valid range: 1-100."
  type        = number
  default     = 20
  validation {
    condition     = var.api_agent_max_scanning_concurrency >= 1 && var.api_agent_max_scanning_concurrency <= 100
    error_message = "`api_agent_max_scanning_concurrency` must be between 1 and 100."
  }
}

variable "api_agent_reject_when_at_capacity" {
  description = "(Optional) When true, the API Agent rejects synchronous scan requests with HTTP 429 when all scanning slots are busy, instead of queuing them."
  type        = bool
  default     = false
}

variable "api_agent_max_queue_wait_seconds" {
  description = "(Optional) Seconds a synchronous scan request waits for a free scanning slot before it is rejected with HTTP 429, when api_agent_reject_when_at_capacity is true. Zero rejects immediately. Valid range: 0-300."
  type        = number
  default     = 0
  validation {
    condition     = var.api_agent_max_queue_wait_seconds >= 0 && var.api_agent_max_queue_wait_seconds <= 300
    error_message = "`api_agent_max_queue_wait_seconds` must be between 0 and 300."
  }
}

variable "api_agent_scanning_engine" {
  description = <<EOF
    The scanning engine for the API Agent.
    Select 'Default' to use the same engine as the global Agent setting.
    Select 'All' to scan every file with ClamAV, Sophos, and Bitdefender simultaneously.
    Valid values: `Default`, `ClamAV`, `Sophos`, `Bitdefender`, `All`
  EOF
  type        = string
  default     = "Default"
  validation {
    condition     = contains(["Default", "ClamAV", "Sophos", "Bitdefender", "All"], var.api_agent_scanning_engine)
    error_message = "`api_agent_scanning_engine` must be one of 'Default', 'ClamAV', 'Sophos', 'Bitdefender', 'All'."
  }
}

variable "api_agent_enable_asynchronous_scanning" {
  description = "(Optional) Enable asynchronous scanning for the API Agent. When enabled, scan requests are queued and processed asynchronously via SQS."
  type        = bool
  default     = false
}

variable "large_file_volume_type" {
  description = <<EOF
    (Optional) EBS volume type used by the Large File Scan (LFS) Fargate task.
    Defaults to `gp2`. Set to `gp3` when an SCP or organizational policy requires gp3 volumes.
    Valid values: `gp2`, `gp3`
  EOF
  type        = string
  default     = "gp2"
  validation {
    condition     = contains(["gp2", "gp3"], var.large_file_volume_type)
    error_message = "`large_file_volume_type` must be one of 'gp2', 'gp3'."
  }
}

# ---------------------------------------------------------------------------------------------------------------------
# SAML SSO (OPTIONAL)
# ---------------------------------------------------------------------------------------------------------------------

variable "sso_provider_name" {
  description = <<EOF
    Optional. Logical name for the SAML Identity Provider in Cognito. This name is what the CSS Console
    renders on the sign-in button (e.g. "AzureAD", "Okta", "Auth0"). No spaces. Must start with a
    letter and contain only letters, numbers, dots, underscores, or hyphens (3-32 chars total).
    Leave null (default) to deploy without SSO.
    Both sso_provider_name and sso_metadata_url must be set together.
  EOF
  type    = string
  default = null
  validation {
    condition     = var.sso_provider_name == null || can(regex("^[A-Za-z][A-Za-z0-9._-]{2,31}$", var.sso_provider_name))
    error_message = "sso_provider_name must start with a letter and contain only letters, numbers, dots, underscores, or hyphens (3-32 chars total)."
  }
}

variable "sso_metadata_url" {
  description = <<EOF
    Optional. SAML federation metadata URL provided by the Identity Provider (e.g. Entra ID
    "App Federation Metadata URL", Okta metadata URL, Auth0 Usage tab metadata URL).
    Required when sso_provider_name is set. Must be an HTTPS URL.
    Both sso_provider_name and sso_metadata_url must be set together.
  EOF
  type    = string
  default = null
  validation {
    condition     = var.sso_metadata_url == null || can(regex("^https://", var.sso_metadata_url))
    error_message = "sso_metadata_url must be a valid HTTPS URL."
  }
}

variable "permissions_boundary_arn" {
  description = <<EOF
    Optional ARN of an IAM managed policy to attach as a permissions boundary on all IAM
    roles this module creates. Leave null (default) if your account does not require a
    permissions boundary.
  EOF
  type    = string
  default = null
}
