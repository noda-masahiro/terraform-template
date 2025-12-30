# Config Module Outputs

output "configuration_recorder_name" {
  description = "Name of the Config Configuration Recorder"
  value       = aws_config_configuration_recorder.main.name
}

output "delivery_channel_name" {
  description = "Name of the Config Delivery Channel"
  value       = aws_config_delivery_channel.main.name
}

