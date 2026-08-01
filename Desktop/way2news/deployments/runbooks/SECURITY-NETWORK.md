# Security and Network Runbook

## Goal

Enforce TLS 1.3 minimum, controlled ingress, and WAF protection before production launch.

## Required Environment Contract

- `TLS_MIN_VERSION` (expected: `TLSv1.3`)
- `TLS_TERMINATION` (expected: `load-balancer`)
- `WAF_ENABLED` (`true` in staging/prod)
- `WAF_PROVIDER` (for example: `cloudflare`, `aws-waf`)

## TLS Baseline

1. Terminate TLS at the external load balancer or ingress gateway.
2. Restrict protocols to TLS 1.3 minimum.
3. Redirect HTTP to HTTPS.
4. Disable weak ciphers and legacy renegotiation.
5. Rotate certificates automatically (ACME or provider-managed certs).

## Kubernetes Ingress Controls

Apply/verify:

- HSTS enabled (`max-age=31536000; includeSubDomains; preload`)
- `X-Forwarded-Proto` and client IP forwarding configured
- Rate limiting on ingress layer (in addition to app-level limits)
- IP allowlists for admin endpoints where applicable

## WAF Baseline Policy

Enable managed rules for:

- OWASP Top 10 signatures
- SQL injection and XSS
- Known bot/user-agent abuse
- Geo/IP reputation filtering

Recommended custom rules:

- Block request bodies over defined size limits
- Rate cap repeated auth failures by source IP/device fingerprint
- Challenge suspicious traffic spikes before origin forwarding

## Validation Checklist

- [ ] TLS scan confirms TLS 1.3 only on public endpoints
- [ ] HTTP requests receive 301/308 redirect to HTTPS
- [ ] WAF logs visible in SIEM/log pipeline
- [ ] WAF block/challenge action tested in staging
- [ ] DDoS protection profile attached to public load balancer

## Incident Quick Response

If active attack is detected:

1. Increase WAF sensitivity to strict mode.
2. Apply temporary geo/IP blocks at edge.
3. Raise ingress and WAF logging verbosity.
4. Coordinate with on-call and provider abuse channels.
