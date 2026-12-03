Release Checklist
-----------------

* Run `cargo fmt`

* Run `cargo fix`

* Edit the `Cargo.toml` to set the new package version.

* Run `cargo update`

* Run `cargo outdated` and review semver incompatible updates. Unless there is a strong motivation otherwise, review and update every dependency.

* Update the AUR package after the tag is pushed: set `pkgver`, put the checksum `makepkg -g` prints into `sha256sums` and run `makepkg --printsrcinfo > .SRCINFO`.
