#!/usr/bin/env bash
# Create or update the stack from the AWS Academy Learner Lab terminal, AWS
# CloudShell, or any shell with AWS credentials.
#   bash scripts/deploy.sh https://github.com/<owner>/badger-dodo-cloud.git [region]
# In the Learner Lab the existing LabInstanceProfile is used; in a normal AWS
# account the stack creates its own least-privilege instance role.
set -euo pipefail

REPO_URL="${1:?Usage: deploy.sh <git-repo-url> [region]}"
REGION="${2:-us-east-1}"
STACK="badger-dodo"
DIR="$(cd "$(dirname "$0")/.." && pwd)"

PROFILE=""
if aws iam get-instance-profile --instance-profile-name LabInstanceProfile >/dev/null 2>&1; then
  PROFILE="LabInstanceProfile"
fi
echo "Instance profile: ${PROFILE:-created by the stack}"

aws cloudformation deploy \
  --region "$REGION" \
  --stack-name "$STACK" \
  --template-file "$DIR/infra/badger-dodo-stack.yaml" \
  --capabilities CAPABILITY_IAM \
  --parameter-overrides GitRepoUrl="$REPO_URL" InstanceProfileName="$PROFILE"

aws cloudformation describe-stacks --region "$REGION" --stack-name "$STACK" \
  --query "Stacks[0].Outputs" --output table
