# Production validation

The November 2026 release was checked through automated GitHub Actions and a separate live acceptance check on 30 November 2026.

## Automated checks

| Control | Result |
| --- | --- |
| Source credential pattern screening | Passed |
| TypeScript and locked dependency installation | Passed |
| Next.js production build | Passed |
| Desktop and mobile browser tests | 42 of 42 passed |
| Production npm advisory audit | Zero known vulnerabilities reported |
| Docker build and smoke test | Passed |
| Approved revision promotion | Passed |

## Initial compressed resource estimates

| Resource | Bytes |
| --- | ---: |
| HTML | 14599 |
| JavaScript | 207591 |
| CSS | 7730 |

These are gzip estimates in the CI environment rather than visitor transfer measurements or Core Web Vitals.

## Live acceptance

The running application revision matched the approved revision. The homepage, English and Dutch profile pages, sitemap, robots file and favicon returned HTTP 200. An unknown page returned HTTP 404. Four sampled services were active and no failed units were listed.

HTTPS and the selected browser security headers were present. The Content Security Policy allows inline scripts and styles. This is not a strict nonce based policy or a formal penetration test.

## Verification limits

The observed results come from the project quality workflow and the owner's terminal checks. Raw logs and private infrastructure details are excluded.

The evidence does not establish continuous availability, full accessibility conformance, actual search indexing, successful player sessions, failure triggered rollback or complete disaster recovery. No field performance or security certification is claimed.
