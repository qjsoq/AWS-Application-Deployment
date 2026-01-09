#!/bin/bash

aws sts get-caller-identity &> /dev/null

if [[ $? -ne 0 ]]; then
    aws login --remote
fi 

aws iam create-user \
    --user-name test-user

aws iam attach-user-policy \
    --user-name test-user \
    --policy-arn arn:aws:iam::aws:policy/AdministratorAccess

creds=$(aws iam create-access-key \
    --user-name test-user)

access_key=$(echo $creds | jq -r '.AccessKey.AccessKeyId')
secret_key=$(echo $creds | jq -r '.AccessKey.SecretAccessKey')
printf "export AWS_ACCESS_KEY_ID=$access_key\nexportAWS_SECRET_ACCESS_KEY=$secret_key" > aws_creds.sh
