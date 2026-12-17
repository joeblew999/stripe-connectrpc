#!/usr/bin/env nu
# Run `wrangler dev` with the secrets in its process environment, never in a file.
#
# The task runs this under `fnox exec --only STRIPE_SECRET_KEY,STRIPE_WEBHOOK_SECRET`,
# so the keys come from NodeWarden. With CLOUDFLARE_INCLUDE_PROCESS_ENV=true wrangler
# hands the process env to the Worker, but only when no .dev.vars exists: so there
# must be none.
#
# Auth is the shared Rauthy-OIDC → Cedar guard, so the worker needs RAUTHY_ISSUER,
# RAUTHY_JWKS_URL and RAUTHY_AUD (plain settings, from your shell's environment).

if (".dev.vars" | path exists) {
    error make {msg: "service/worker/.dev.vars exists, so wrangler would read it and ignore the keys fnox hands over. Delete it: the keys live in NodeWarden."}
}
print "  note: needs a reachable Rauthy (RAUTHY_ISSUER / RAUTHY_JWKS_URL) to verify tokens."
with-env {CLOUDFLARE_INCLUDE_PROCESS_ENV: "true"} { ^wrangler dev }
