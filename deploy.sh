#!/usr/bin/env bash
# Uploads getscaledup.co to the scaledup-website stack's bucket, then clears the CloudFront cache.
# Usage (from anywhere): company-site/deploy.sh   Set AWS_PROFILE to use a profile other than "clarity".
set -euo pipefail

PROFILE="${AWS_PROFILE:-clarity}"
STACK="scaledup-website"
REGION="us-east-1"
cd "$(dirname "$0")"

out() {
  aws cloudformation describe-stacks --profile "$PROFILE" --region "$REGION" --stack-name "$STACK" \
    --query "Stacks[0].Outputs[?OutputKey=='$1'].OutputValue" --output text
}

rm -rf dist && mkdir dist && cp src/*.html dist/ && cp -R assets dist/assets
BUCKET="$(out BucketName)"
DIST="$(out DistributionId)"
aws s3 sync dist "s3://$BUCKET" --profile "$PROFILE" --delete --exclude "*.html" --cache-control "public, max-age=604800"
aws s3 sync dist "s3://$BUCKET" --profile "$PROFILE" --exclude "*" --include "*.html" \
  --cache-control "public, max-age=300" --content-type "text/html; charset=utf-8"
aws cloudfront create-invalidation --profile "$PROFILE" --distribution-id "$DIST" --paths "/*" --query "Invalidation.Status" --output text
echo "Deployed: $(out SiteUrl)"
