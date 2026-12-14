# Security scan results
 
Every push to `main` runs the pipeline in `.github/workflows/security-scan.yml`. This page records the first scan, the fixes I made, and the findings I accepted, with reasons.
 
- Baseline scan: workflow run #1 (commit `3df866e`)
- After fixes: workflow run #4 (commit `1e92bbe`)
 
## Results
 
| Tool | What it checks | Before | After |
| --- | --- | --- | --- |
| gitleaks | Secrets in code and history | 0 | 0 |
| Semgrep | Code and workflow patterns (SAST) | 2 | 0 |
| Bandit | Python security issues (SAST) | 1 | 1 |
| Trivy (repo) | High/Critical in dependencies | 0 | 0 |
| Trivy (repo) | Dockerfile misconfigurations | 1 (Low) | 0 |
| Trivy (image) | High/Critical in the container image | 61 | 52 |
| OWASP ZAP | Baseline scan of the running app | 10 | 10 |
 
## Fixed
 
| Finding | Tool | Fix |
| --- | --- | --- |
| `actions/checkout` and `actions/upload-artifact` referenced by a mutable tag (2 findings) | Semgrep | Pinned both actions to full commit SHAs. A tag can be repointed by the action's owner, which is a supply-chain risk for the pipeline itself. |
| Operating-system packages with an available patch: openssl, libc6, libc-bin, libzstd (9 findings) | Trivy (image) | Added `apt-get upgrade -y` to the Dockerfile so the image installs current Debian security patches. |
| No `HEALTHCHECK` in the Dockerfile (Low) | Trivy (config) | Added a `HEALTHCHECK` that requests the app on port 7860. |
 
## Accepted risks
 
| Finding | Tool | Count | Why it is accepted |
| --- | --- | --- | --- |
| B104: app binds to `0.0.0.0` (`app.py`, line 40) | Bandit | 1 | A container must listen on all interfaces for Docker port publishing to reach the app. Exposure is controlled by what the container's port is mapped to, not by the bind address. |
| Debian packages with no fixed version published: util-linux family (bsdutils, libblkid1, liblastlog2-2, libmount1, libsmartcols1, libuuid1, login, mount, util-linux), libsqlite3-0, ncurses (4 packages), libsystemd0, libudev1, libacl1, perl-base | Trivy (image) | 47 | The Debian maintainers have not released a fixed version, so there is nothing to upgrade to. I will re-scan when the base image is updated. |
| urllib3 2.7.0, msgpack 1.1.2, setuptools 70.3.0 | Trivy (image) | 5 | These sit in the Python base image layer, not in the layer that installs my `requirements.txt`, so pinning newer versions in `requirements.txt` did not change them. They should clear when the base image is updated. Still to investigate: whether the app uses them at runtime. |
| Missing HTTP security headers: Content-Security-Policy, anti-clickjacking, Cross-Origin-Embedder/Opener/Resource-Policy, Permissions-Policy, X-Content-Type-Options | OWASP ZAP | 7 | Gradio's built-in server does not set these. Adding them means putting the app behind middleware or a reverse proxy, and a strict Content-Security-Policy can break Gradio's interface. Not addressed yet. |
| Suspicious comments, "Modern Web Application", storable and cacheable content | OWASP ZAP | 3 | Informational only. No action needed. |
 
## Known risk: model loading
 
`app.py` loads the model with `safe_mode=False`, which Keras requires for the model's `Lambda` preprocessing layer and which can execute code stored in a model file. Neither Semgrep nor Bandit flagged it. The model file is one I trained myself and the app never loads a user-supplied model.
 
## Limits
 
A scanner reporting zero findings only means it found nothing it knows how to look for. The ZAP baseline scan is passive, so it does not try to exploit the app. These counts are a snapshot and will change as new vulnerabilities are published.
 
