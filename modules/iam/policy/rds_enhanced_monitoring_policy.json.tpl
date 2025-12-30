{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": [
        "logs:CreateLogGroup",
        "logs:PutRetentionPolicy"
      ],
      "Effect": "Allow",
      "Resource": [
        "arn:aws:logs:ap-northeast-1:112233456789:log-group:/aws/rds/${env}-project-postgresql-rds/osmetrics"
      ],
      "Sid": "EnableCreationAndManagementOfRDSCloudwatchLogGroups"
    },
    {
      "Action": [
        "logs:CreateLogStream",
        "logs:PutLogEvents",
        "logs:DescribeLogStreams",
        "logs:GetLogEvents"
      ],
      "Effect": "Allow",
      "Resource": [
        "arn:aws:logs:ap-northeast-1:112233456789:log-group:/aws/rds/${env}-project-postgresql-rds/osmetrics:log-stream:*"
      ],
      "Sid": "EnableCreationAndManagementOfRDSCloudwatchLogStreams"
    }
  ]
}
