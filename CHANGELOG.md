# @czfabrics/front-ready

## 0.1.0

### Minor Changes

- 57903c8: First stable release: build a static frontend and deploy it to an S3 bucket, configured
  from a `frontready.config.ts` file.

    - Angular, read from `angular.json`, Astro, read from `astro.config.*`, and any other
      front through a custom build command and output folder.
    - Any S3-compatible host (AWS, OVH, …), with one bucket per environment named
      `<namePrefix>-<identifier>` and normalized into a valid bucket name. Without
      `credentials`, the AWS SDK's default credential chain is used, and `.env` is loaded
      before the config.
    - `create` creates the bucket after a confirmation, makes it publicly readable and
      configures static website hosting; on a bucket that already exists it does nothing.
      Public read goes through ACLs by default (`accessMode: 'acl'`), or through a bucket
      policy with `accessMode: 'policy'`, which AWS buckets need.
    - `check` validates the config, checks that the bucket exists (failing if not), reports
      whether it already holds objects, and warns when the configured build does not hash
      its chunks.
    - `deploy` runs an optional prebuild command, builds, then uploads with the right content
      type and `Cache-Control`, the index document last; `--yes` or `CI` skips its
      confirmation. `upload.exclude` skips keys by regex and `upload.concurrency` sets the
      number of parallel uploads (50 by default).
    - Default cache rules per front type, merged with your own or turned off.
    - Exit codes `0` on success, `1` on failure and `130` on cancel.
