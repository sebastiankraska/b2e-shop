variable "budget_email" {
  type        = string
  description = "Address that receives the cost alarms. Set it in the gitignored live.tfvars."

  validation {
    condition     = can(regex("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$", var.budget_email))
    error_message = "budget_email must be one email address."
  }
}

variable "route53_zone" {
  type        = string
  description = "Domain whose public hosted zone is already in Route 53. Only our own records are added."
}

variable "hostname" {
  type        = string
  description = "Public address of the shop, inside route53_zone."

  validation {
    condition     = can(regex("^[a-z0-9-]+(\\.[a-z0-9-]+)+$", var.hostname))
    error_message = "hostname must be a lower-case domain name."
  }
}

variable "demo_hostname" {
  type        = string
  description = "Public address of the KI demo, inside route53_zone."

  validation {
    condition     = can(regex("^[a-z0-9-]+(\\.[a-z0-9-]+)+$", var.demo_hostname))
    error_message = "demo_hostname must be a lower-case domain name."
  }
}

variable "intro_hostname" {
  type        = string
  description = "Public address of the intro page, inside route53_zone."

  validation {
    condition     = can(regex("^[a-z0-9-]+(\\.[a-z0-9-]+)+$", var.intro_hostname))
    error_message = "intro_hostname must be a lower-case domain name."
  }
}

variable "demo_path" {
  type        = string
  description = "Folder of the KI demo's repository. Its page files are uploaded as they are."
  default     = "../../2026-12-19-ki-demo"
}

variable "github_owner" {
  type        = string
  description = "GitHub account that owns the repository."
}

variable "github_repository" {
  type        = string
  description = "The shop's repository."
  default     = "nordfunk-shop"
}

variable "github_branch" {
  type        = string
  description = "Only this branch may deploy."
  default     = "main"
}

variable "instance_type" {
  type        = string
  description = "Host size. t3.medium needs a higher budget before apply."
  default     = "t3.small"

  validation {
    condition     = contains(["t3.small", "t3.medium"], var.instance_type)
    error_message = "instance_type must be t3.small or t3.medium."
  }
}

variable "root_volume_gb" {
  type        = number
  description = "Encrypted gp3 root volume in GiB. It holds the SQLite databases and the pictures."
  default     = 16

  validation {
    condition     = var.root_volume_gb >= 16 && var.root_volume_gb <= 32
    error_message = "root_volume_gb must be from 16 to 32."
  }
}


variable "budget_limit_amount" {
  type        = string
  description = "Monthly cost alarm for the whole account. Notifications do not stop spend."
  default     = "30"
}

variable "daily_limit_amount" {
  type        = string
  description = "Daily cost alarm. The host costs less than one a day."
  default     = "3"
}

variable "preview_gate" {
  type        = bool
  description = "Only browsers that opened a preview link get in. Set to false to share the sites."
  default     = true
}

variable "github_intro_repository" {
  type        = string
  description = "Repository of the intro page, a static site."
  default     = "b2e-intro"
}

variable "github_public_repository" {
  type        = string
  description = "The public copy of this shop, which the text links to."
  default     = "b2e-shop"
}
