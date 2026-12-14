variable "environment_name" {
  description = "Numele environmentului"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.environment_name)) && var.environment_name != "default"
    error_message = "Numele environmentului trebuie sa fie format doar din litere mici, cifre si cratime, cu lungimea intre 3 si 20 de caractere, si nu poate fi 'default'."
  }
}

variable "location" {
  description = "Locatia pentru resursele Azure"
  type        = string
  default     = "eastus"
}

variable "stack_type" {
  description = "Tipul de stack pentru resursele Azure"
  type        = string
  validation {
    condition     = contains(["iaas", "paas"], var.stack_type)
    error_message = "Tipul de stack trebuie sa fie 'iaas' sau 'paas'."
  }
}

variable "instance_tier" {
  description = "Dimensiunea resurselor"
  type        = string
  default     = "small"

  validation {
    condition     = contains(["small", "medium"], var.instance_tier)
    error_message = "value must be one of 'small' or 'medium'"
  }
}

variable "requested_by" {
  description = "Numele persoanei care a solicitat resursele"
  type        = string
}

variable "issue_number" {
  description = "Numarul issue-ului asociat"
  type        = string
}
