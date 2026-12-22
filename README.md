# Website Screenshot World: capture a page

A GitHub Action that saves a screenshot or a PDF of a web page from a workflow. The usual place for it is after a
deploy: the workflow keeps a picture of the page as it looked when that version went live.

It runs the official [`wsw` command line](https://github.com/websitescreenshotworld/websitescreenshotworld-cli) of
[Website Screenshot World](https://www.websitescreenshotworld.com). The page is opened in a real browser on our side,
so the runner needs no browser.

```yaml
- uses: websitescreenshotworld/screenshot-action@v1.0.0
  with:
    url: https://example.com/
    api-key: ${{ secrets.WSW_INSTANT_SNAP_API_KEY }}
```

That saves `screenshot.png`, a full-page PNG, in the workspace.

## Before you start

1. Create an account at [websitescreenshotworld.com](https://www.websitescreenshotworld.com). The free trial is one
   month and 100 captures, with no card.
2. In the dashboard, open Developer Tools, API Keys, and create an Instant Snap key. It starts with `wsw_api_`.
3. In your repository, open Settings, Secrets and variables, Actions, and add the key as a secret named
   `WSW_INSTANT_SNAP_API_KEY`.

Every run of the action makes one capture and counts against your plan.

## A screenshot after each deploy

```yaml
name: Deploy

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-24.04
    steps:
      # ... your deploy steps ...

      - name: Screenshot the live page
        id: shot
        uses: websitescreenshotworld/screenshot-action@v1.0.0
        with:
          url: https://example.com/
          api-key: ${{ secrets.WSW_INSTANT_SNAP_API_KEY }}
          output: shots/home-${{ github.sha }}.png

      - name: Keep the screenshot with the run
        uses: actions/upload-artifact@v7.0.2
        with:
          name: screenshot-${{ github.sha }}
          path: ${{ steps.shot.outputs.file }}
```

## Inputs

| Input           | Default          | What it does                                                             |
| --------------- | ---------------- | ------------------------------------------------------------------------ |
| `url`           | required         | The address of the page.                                                 |
| `api-key`       | required         | Your Instant Snap key. Pass it from a secret.                            |
| `type`          | `screenshot`     | `screenshot` or `pdf`.                                                   |
| `output`        | `screenshot.png` | Where to save the file. `page.pdf` for a PDF.                            |
| `format`        | `png`            | `png`, `jpeg`, `webp` or `tiff`. For a PDF: `image_pdf` or `document_pdf`. |
| `full-page`     | `true`           | The whole page, not only the window. Screenshots only.                   |
| `width`         | `1920`           | Browser window width in pixels.                                          |
| `height`        | `1080`           | Browser window height in pixels.                                         |
| `device`        |                  | A phone or tablet to emulate, such as `Pixel 7`.                         |
| `country`       |                  | Capture from another country, such as `gb`.                              |
| `hide`          |                  | Elements to hide: comma-separated CSS selectors.                         |
| `allow-pop-ups` | `false`          | `true` leaves cookie banners and pop-ups in the picture.                 |
| `allow-ads`     | `false`          | `true` leaves ads in the picture.                                        |
| `cli-version`   | `0.2.2`          | The version of `@websitescreenshotworld/cli` the action runs.            |

## Output

| Output | What it is                  |
| ------ | --------------------------- |
| `file` | The path of the saved file. |

## More examples

A phone view from the United Kingdom, with the cookie notice left in:

```yaml
- uses: websitescreenshotworld/screenshot-action@v1.0.0
  with:
    url: https://example.com/pricing
    api-key: ${{ secrets.WSW_INSTANT_SNAP_API_KEY }}
    device: Pixel 7
    country: gb
    allow-pop-ups: "true"
    output: pricing-phone.png
```

A PDF with selectable text:

```yaml
- uses: websitescreenshotworld/screenshot-action@v1.0.0
  with:
    url: https://example.com/terms
    api-key: ${{ secrets.WSW_INSTANT_SNAP_API_KEY }}
    type: pdf
    format: document_pdf
    output: terms.pdf
```

## What to know

- The page must be reachable from the internet. A preview behind a login or on a private network cannot be captured.
- The action fails the step when the capture fails, so a broken page stops the job. Add `continue-on-error: true` to
  the step if the screenshot should never block a deploy.
- For a capture on a schedule with a dated history and change alerts, without a workflow, use an Auto Schedule in the
  dashboard.
- Anything the action does not offer as an input, the command line does: see the
  [`wsw` options](https://github.com/websitescreenshotworld/websitescreenshotworld-cli#captures).

## Getting help

- **A bug in this action, or something it is missing:**
  [open an issue](https://github.com/websitescreenshotworld/screenshot-action/issues).
- **Your account, your plan or a capture that did not come out right:** email
  support@websitescreenshotworld.com. Please leave API keys out of issues and emails.
- **How the API works:** the
  [API reference](https://www.websitescreenshotworld.com/api-documentation/developer-api).
- **Whether the service is up:** [status.websitescreenshotworld.com](https://status.websitescreenshotworld.com).
- **A security problem:** email support@websitescreenshotworld.com with "Security" in the subject, and do
  not open a public issue.

## License

MIT. See [LICENSE](LICENSE).
