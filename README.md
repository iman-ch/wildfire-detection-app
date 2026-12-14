# wildfire-detection-app

A satellite-image wildfire classifier (MobileNetV2 transfer learning) served through a Gradio web app, packaged in Docker, and checked by an automated security-scanning pipeline in GitHub Actions.

The model comes from my own CP322 machine learning project. This repo treats it like a small production service and adds the security checks around it.

## Repo Contains

| File | Purpose |
| --- | --- |
| `wildfire_training.ipynb` | Model training and evaluation (Colab notebook) |
| `wildfire_mobilenet.keras` | Saved MobileNetV2 model used by the app |
| `app.py` | Gradio app: loads the model and classifies an uploaded image |
| `requirements.txt` | Pinned Python dependencies |
| `Dockerfile` | Builds the app image (Python 3.13, runs as a non-root user) |
| `.github/workflows/security-scan.yml` | Security-scanning pipeline |
| `SECURITY.md` | Scan results before and after fixes |

## Model

- Data: [Kaggle wildfire prediction dataset](https://www.kaggle.com/datasets/abdelghaniaaba/wildfire-prediction-dataset), 42,850 satellite images (30,250 train, 6,300 validation, 6,300 test).
- Test accuracy: baseline CNN 97.32%, MobileNetV2 97.16%.
- An ensemble of the two models reached 98.15% accuracy (F1 0.9832) in the notebook. The deployed app serves MobileNetV2 only.

## Security pipeline

The workflow runs on every push to `main` and can also be started manually from the Actions tab.

| Tool | Type | What it checks |
| --- | --- | --- |
| gitleaks | Secrets scanning | Hard-coded passwords and API keys |
| Semgrep | SAST | Insecure code patterns (OWASP Top 10 rules) |
| Bandit | SAST | Python-specific security issues |
| Trivy (repo) | SCA and config | Vulnerable dependencies, configuration mistakes |
| Trivy (image) | Container scanning | Vulnerabilities in the built Docker image |
| OWASP ZAP | DAST | Baseline attack scan of the running app |

GitHub's built-in CodeQL, Dependabot and secret scanning are also enabled on this repo.

Each scan writes a JSON or HTML report. The run page shows a summary of the counts, and the full reports are attached to the run as the `security-reports` artifact.

## Known risk

`app.py` loads the model with `safe_mode=False`. Keras requires this to load the model's `Lambda` preprocessing layer, and it can execute code stored in a model file. This is acceptable here because the model file is one I trained myself and the app never loads a user-supplied model. Do not point it at an untrusted model file.

## Run locally

```bash
docker build -t wildfire-app .
docker run -p 7860:7860 wildfire-app
```

Then open http://localhost:7860 and upload a satellite image.
