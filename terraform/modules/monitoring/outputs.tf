output "log_analytics_workspace_id" {
  value = azurerm_log_analytics_workspace.this.id
}
output "container_insights_dcr_id" {
  value = azurerm_monitor_data_collection_rule.container_insights.id
}
