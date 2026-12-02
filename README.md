# getscaledup.co

The website for Scaled Up Partners, LLC: one page (`src/index.html`), a 404 page, and `assets/`.

Hosting is its own AWS stack, `scaledup-website`, in us-east-1: a private S3 bucket behind CloudFront with HTTPS, and DNS in Route 53 (`infra/template.yaml`).

## Updating

Edit `src/index.html`, then:

```bash
./deploy.sh
```

## First-time setup

1. Create the DNS zone, then copy the existing records into it from `infra/dns-records.json` (email depends on them: Google Workspace MX, SPF, DMARC, Google site verification, and the SES DKIM records used for Spool's account email). Keep that file up to date if records change.
2. Switch the domain's nameservers at the registrar to the zone's four nameservers.
3. Deploy the stack, then upload:

```bash
aws cloudformation deploy --profile clarity --region us-east-1 --stack-name scaledup-website --template-file infra/template.yaml --parameter-overrides HostedZoneId=ZONE_ID
./deploy.sh
```
