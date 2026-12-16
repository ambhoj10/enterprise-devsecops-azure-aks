project_name         = "devsecops"
location             = "centralindia"
resource_group_name  = "rg-devsecops-tfstate-ci"
storage_account_name = "stdevsecopstfstate1234"

state_containers = [
  "bootstrap",
  "dev",
  "prod"
]

# Example amount assuming INR billing currency.
monthly_budget = 2000

budget_alert_emails = [
  "your-email@example.com"
]

tags = {
  Project     = "Enterprise-DevSecOps"
  Environment = "Shared"
  ManagedBy   = "Terraform"
  Purpose     = "Platform-Foundation"
}

budget_start_date = "2026-12-01T00:00:00Z"

# Replace with your Microsoft Entra user Object ID.
bootstrap_admin_object_id = "00000000-0000-0000-0000-000000000000"
