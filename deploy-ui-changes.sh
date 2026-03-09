#!/bin/bash

# Deploy LCA UI changes for Connect integration
# This script rebuilds and deploys the modified UI

set -e

echo "=========================================="
echo "Deploying LCA UI Changes for Connect"
echo "=========================================="

# Navigate to UI directory
cd lca-ai-stack/source/ui

echo ""
echo "Step 1: Installing dependencies..."
npm install

echo ""
echo "Step 2: Building UI..."
npm run build

echo ""
echo "Step 3: Getting CloudFormation stack outputs..."
STACK_NAME="YOUR_STACK_NAME"  # Replace with your actual stack name

# Get S3 bucket and CloudFront distribution from stack outputs
WEB_BUCKET=$(aws cloudformation describe-stacks \
  --stack-name $STACK_NAME \
  --query "Stacks[0].Outputs[?OutputKey=='WebAppBucket'].OutputValue" \
  --output text 2>/dev/null || echo "")

CLOUDFRONT_ID=$(aws cloudformation describe-stacks \
  --stack-name $STACK_NAME \
  --query "Stacks[0].Outputs[?OutputKey=='CloudFrontDistributionId'].OutputValue" \
  --output text 2>/dev/null || echo "")

if [ -z "$WEB_BUCKET" ] || [ -z "$CLOUDFRONT_ID" ]; then
  echo ""
  echo "ERROR: Could not get stack outputs. Please update STACK_NAME in this script."
  echo "Or manually run:"
  echo "  aws s3 sync build/ s3://YOUR-BUCKET-NAME/"
  echo "  aws cloudfront create-invalidation --distribution-id YOUR-DIST-ID --paths '/*'"
  exit 1
fi

echo ""
echo "Step 4: Uploading to S3 bucket: $WEB_BUCKET"
aws s3 sync build/ s3://$WEB_BUCKET/

echo ""
echo "Step 5: Invalidating CloudFront cache: $CLOUDFRONT_ID"
aws cloudfront create-invalidation \
  --distribution-id $CLOUDFRONT_ID \
  --paths "/*"

echo ""
echo "=========================================="
echo "✅ Deployment Complete!"
echo "=========================================="
echo ""
echo "Next steps:"
echo "1. Go to Amazon Connect Console"
echo "2. Navigate to: Instance → Third-party applications → LCA → Edit"
echo "3. Update Access URL to: https://YOUR-LCA-URL.cloudfront.net?agentId=\$AGENT.username\$"
echo "4. Save and test from Connect Agent Workspace"
echo ""
