# Deployment (AWS Amplify)

The Flutter web app is hosted on AWS Amplify from the GitHub repo
`Geneza-Tech/autographa_survey_flutter`.

| Branch    | Environment | Domain                          | Env file          |
|-----------|-------------|---------------------------------|-------------------|
| `main`    | production  | `survey.autographa.org`         | `.env.production` |
| `phase_2` | staging     | `staging.survey.autographa.org` | `.env.staging`    |

Any other branch connected in Amplify builds as staging.

## Files in the repo

- `amplify.yml`: Amplify build settings. Runs `scripts/build_web.sh` and serves `build/web`.
- `scripts/build_web.sh`: installs Flutter 3.50.1, picks the env file, fetches the private `survey_kit` package, and builds the app.
- `customHttp.yml`: response headers. `index.html`, `flutter_bootstrap.js` and the service worker are never cached.
- `.env.production` / `.env.staging`: public build settings (API URLs). These are compiled into the app, so never put secrets in them.

## 1. Create the app

1. AWS Console → **Amplify** → **Create new app** → **GitHub**.
2. Authorize the Amplify GitHub App for the **Geneza-Tech** org. Allow the repo `autographa_survey_flutter`.
3. Pick the repo and the branch **`main`**.
4. Build settings: Amplify detects `amplify.yml`. Leave it as is.
5. Add the environment variables (step 2) before the first deploy, then **Save and deploy**.
6. **App settings → Branch settings → Add branch** → `phase_2`.

## 2. Environment variables

Hosting → **Environment variables** → **Manage variables**.

| Variable       | Value                                   | Required |
|----------------|-----------------------------------------|----------|
| `GITHUB_TOKEN` | GitHub fine-grained token, read-only **Contents** access to `Geneza-Tech/fluttert_package_autographa_survey_kit` | Yes |
| `BUILD_ENV`    | `production` or `staging`               | No. Default: `main` is production, every other branch is staging. |
| `SURVEY_API_URL`, `AUTH_API_URL`, `APP_ENV`, `ENABLE_LOGGING` | Overrides the value in the `.env` file | No |

Use **branch overrides** for a value that only applies to one branch.

## 3. Rewrite rule (required, console only)

Flutter is a single-page app, so every route must return `index.html`.
Hosting → **Rewrites and redirects** → **Manage** → **Add rule**:

- Source: `</^[^.]+$|\.(?!(css|gif|ico|jpg|js|png|txt|svg|woff|woff2|ttf|map|json|wasm|mjs|otf)$)([^.]+$)/>`
- Target: `/index.html`
- Type: `200 (Rewrite)`

Without this rule, refreshing a page or opening a deep link gives a 404.

## 4. Custom domains

Hosting → **Custom domains** → **Add domain** → `autographa.org`.

1. Map the subdomains:
   - `survey` → branch `main`
   - `staging.survey` → branch `phase_2`
   - Turn **off** the root (`autographa.org`) and `www` entries. Those belong to the main website.
2. SSL: keep **Amplify managed certificate**.
3. Add the DNS records Amplify shows, at the DNS provider for `autographa.org`:
   - One **CNAME** for certificate validation (`_xxxx.autographa.org` → `_yyyy.acm-validations.aws`).
   - **CNAME** `survey` → `xxxx.cloudfront.net` (value shown by Amplify).
   - **CNAME** `staging.survey` → `xxxx.cloudfront.net` (value shown by Amplify).
   - If `autographa.org` is in Route 53 in the same AWS account, Amplify adds these records itself.
   - If the DNS is on Cloudflare, set these records to **DNS only** (grey cloud).
4. Wait for the status to show **Available**. This usually takes 15–30 minutes, and can take up to 48 hours.
5. If `survey` or `staging.survey` already points to Vercel, replace the old record. Don't add a second one.

## 5. Backend

- The survey and auth APIs must allow requests (CORS) from `https://survey.autographa.org`, `https://staging.survey.autographa.org` and the `*.amplifyapp.com` URLs.

## 6. Deploying

- Push to `main` to deploy production. Push to `phase_2` to deploy staging.
- To check a build, open the build log and look for `BUILD_ENV: production, using .env.production` and `Using GITHUB_TOKEN`.
- To roll back: Amplify → branch → **Deployments** → redeploy an earlier build.
- The first build takes longer, because it downloads Flutter.

## Local build

```bash
BUILD_ENV=staging bash scripts/build_web.sh   # output in build/web
```
