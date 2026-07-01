# Deploying to GitHub Pages

This demo includes a GitHub Actions workflow at `.github/workflows/deploy.yml`.

## First-time setup
1. Create a new GitHub repository.
2. Push this project to the repository's `main` branch.
3. On GitHub, open **Settings → Pages**.
4. Set **Source** to **GitHub Actions**.
5. Open the **Actions** tab and wait for the deploy workflow to finish.

The public link will look like:

`https://YOUR_USERNAME.github.io/YOUR_REPO_NAME/`

## Important note
The workflow builds Flutter web with:

`flutter build web --release --base-href "/${{ github.event.repository.name }}/"`

This is correct for normal project pages. If you publish to a root repository named `YOUR_USERNAME.github.io`, change the build command base href to `/`.
