After `npm run seed:emulator`, from `egyptory/` with the emulator running and `$env:FIRESTORE_EMULATOR_HOST="127.0.0.1:8085"` set, run `node seed/prune_stale_subelements.js` to list sub-element docs that are no longer in the seed (dry run).
Run it again with `--apply` to delete exactly those docs.
