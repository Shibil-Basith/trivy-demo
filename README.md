# Trivy Python Image Scanning Lab

A deliberately outdated Python/Flask container image for practicing Trivy image vulnerability scanning and remediation.

> **LAB ONLY:** The initial dependency pins are intentionally outdated. Do not use them in production.

## Vulnerabilities used in this lab

| Package | Initial version | CVE | Fixed version |
|---|---:|---|---:|
| Flask | 2.2.2 | CVE-2023-30861 | 2.2.5 |
| setuptools | 69.5.1 | CVE-2024-6345 | 70.0.0 |

The CVE fixed-version information is the target for this exercise. Trivy's actual findings depend on its vulnerability database and package detection.

## Project files

```text
trivy-setuptools-lab/
├── app.py
├── requirements.txt
├── requirements-fixed.txt
├── Dockerfile
├── README.md
└── .gitignore
```

## Prerequisites

- Docker
- Trivy

## 1. Build the vulnerable image (v1)

```bash
docker build --no-cache -t trivy-python-lab:v1 .
```

## 2. Verify installed package versions

```bash
docker run --rm trivy-python-lab:v1 python -m pip show Flask setuptools
```

Expected direct dependency versions:
- Flask 2.2.2
- setuptools 69.5.1

## 3. Scan the vulnerable image

```bash
trivy image --scanners vuln trivy-python-lab:v1
```

To focus on HIGH and CRITICAL findings:

```bash
trivy image --scanners vuln --severity HIGH,CRITICAL trivy-python-lab:v1
```

Find the entries for Flask / CVE-2023-30861 and setuptools / CVE-2024-6345. Review the installed and fixed versions in the report.

To make matching findings fail a CI command:

```bash
trivy image --scanners vuln --severity HIGH,CRITICAL --exit-code 1 trivy-python-lab:v1
```

## 4. Update the dependencies

Replace the vulnerable requirements file with the fixed dependency pins:

```bash
cp requirements-fixed.txt requirements.txt
```

The lab updates:
- Flask from 2.2.2 to 2.2.5.
- setuptools from 69.5.1 to 70.0.0.

## 5. Build the updated image (v2)

```bash
docker build --no-cache -t trivy-python-lab:v2 .
```

## 6. Verify the updated package versions

```bash
docker run --rm trivy-python-lab:v2 python -m pip show Flask setuptools
```

## 7. Scan the updated image

```bash
trivy image --scanners vuln trivy-python-lab:v2
```

Compare the v1 and v2 reports. The two targeted CVEs should no longer be associated with the updated direct dependency versions when Trivy's database recognizes the fixed versions. Other findings may remain in transitive dependencies or the base image.

## 8. Run the application (optional)

```bash
docker run --rm -p 5000:5000 trivy-python-lab:v2
```

Open `http://localhost:5000`.

## Learning outcome

1. Build an image containing outdated dependencies.
2. Scan the image with Trivy.
3. Identify vulnerable packages, CVE IDs, severity, and fixed versions.
4. Update dependencies.
5. Rebuild with a new image tag.
6. Scan again and compare results.

## Important notes

- This lab demonstrates detection and remediation, not exploitation.
- Trivy does not automatically update packages.
- The base image is also scanned, so unrelated findings can remain.
- `--severity` filters results; `--exit-code 1` makes the scan return a failing exit code when matching vulnerabilities are found.
- Vulnerability databases and severity classifications can change. If a target CVE does not appear, update Trivy's database and inspect the package/version detection before the workshop.
