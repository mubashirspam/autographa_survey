# Hosting on AWS Amplify

AWS Amplify is connected to the GitHub repo `Geneza-Tech/autographa_survey_flutter`. It builds the app in AWS and deploys it automatically on every push.

| Branch    | Site                                  |
|-----------|---------------------------------------|
| `main`    | https://survey.autographa.org         |
| `staging` | https://staging.survey.autographa.org |

The build settings are already in the repo: `amplify.yml`, `scripts/build_web.sh` and `customHttp.yml`.

## 1. Create the app
1. AWS Console → **Amplify → Create new app → GitHub**.
2. Allow Amplify to access the **Geneza-Tech** org, then select the repo and the branch `main`.
3. Leave the build settings as they are (Amplify reads `amplify.yml`).
4. Add the environment variable from step 2, then click **Save and deploy**.
5. **Branch settings → Add branch → `staging`**.

## 2. Environment variable
Hosting → **Environment variables**:

| Name           | Value |
|----------------|-------|
| `GITHUB_TOKEN` | GitHub fine-grained token with read-only **Contents** access to `Geneza-Tech/fluttert_package_autographa_survey_kit` |

`main` builds with `.env.production`. Every other branch builds with `.env.staging`.

## 3. Rewrite rule
Hosting → **Rewrites and redirects → Add rule**:
- Source: `</^[^.]+$|\.(?!(css|gif|ico|jpg|js|png|txt|svg|woff|woff2|ttf|map|json|wasm|mjs|otf)$)([^.]+$)/>`
- Target: `/index.html`
- Type: `200 (Rewrite)`

## 4. Domains
Hosting → **Custom domains → Add domain** → `autographa.org`:
1. Map `survey` → `main` and `staging.survey` → `staging`. Remove the root and `www` entries.
2. Add the CNAME records Amplify shows at your DNS provider: one for the SSL check, plus `survey` and `staging.survey`. On Cloudflare, set them to **DNS only**.
3. Wait until the status says **Available** (usually 15–30 minutes).

## 5. Backend
Allow CORS requests from `https://survey.autographa.org` and `https://staging.survey.autographa.org`.

## Releasing
- Push to `staging` → test on the staging site → merge into `main` → production deploys.
- To roll back: branch → **Deployments** → **Redeploy this version** on an earlier build.
