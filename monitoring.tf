
# Dashboard for alert trigger
resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = lower("${var.resource_prefix}-c7n-metrics")
  dashboard_body = <<EOF
{
    "widgets": [
        {
            "type": "metric",
            "x": 0,
            "y": 0,
            "width": 24,
            "height": 6,
            "properties": {
                "metrics": [
                    [ "AWS/Lambda", "Invocations", "FunctionName", "cloud-custodian-mailer", "Resource", "cloud-custodian-mailer", { "id": "m1" } ],
                    [ ".", "Duration", ".", ".", ".", ".", { "id": "m2" } ],
                    [ { "expression": "ANOMALY_DETECTION_BAND(m2, 3)", "label": "Duration Anomoly Detection", "id": "e1", "region": "us-east-1" } ],
                    [ "AWS/Lambda", "Errors", "FunctionName", "cloud-custodian-mailer", "Resource", "cloud-custodian-mailer", { "id": "m3" } ]
                ],
                "view": "singleValue",
                "region": "us-east-1",
                "stat": "Average",
                "period": 300,
                "title": "Cloud Custodian Mailer Lambda Metrics"
            }
        }
    ]
}
  EOF
}

