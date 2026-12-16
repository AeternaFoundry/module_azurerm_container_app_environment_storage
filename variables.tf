variable "container_app_environment_storages" {
  description = <<EOT
Map of container_app_environment_storages, attributes below
Required:
    - access_mode
    - container_app_environment_id
    - name
    - share_name
Optional:
    - access_key
    - access_key_key_vault_id (with access_key_key_vault_secret_name, reads access_key from Key Vault instead)
    - access_key_key_vault_secret_name (with access_key_key_vault_id, reads access_key from Key Vault instead)
    - account_name
    - nfs_server_url
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    access_mode                      = string
    container_app_environment_id     = string
    name                             = string
    share_name                       = string
    access_key                       = optional(string)
    access_key_key_vault_id          = optional(string)
    access_key_key_vault_secret_name = optional(string)
    account_name                     = optional(string)
    nfs_server_url                   = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_storages : (
        (v.access_key_key_vault_id == null) == (v.access_key_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both access_key_key_vault_id and access_key_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_storages : (
        can(regex("^(/[^/]+/[^/]+)+$", v.container_app_environment_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_storages : (
        v.account_name == null || (can(regex("\\A([a-z0-9]{3,24})\\z", v.account_name)))
      )
    ])
    error_message = "can only consist of lowercase letters and numbers, and must be between 3 and 24 characters long"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_storages : (
        v.access_key == null || (length(v.access_key) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_storages : (
        contains(["ReadOnly", "ReadWrite"], v.access_mode)
      )
    ])
    error_message = "must be one of: \"ReadOnly\", \"ReadWrite\""
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_storages : (
        v.nfs_server_url == null || (length(v.nfs_server_url) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

