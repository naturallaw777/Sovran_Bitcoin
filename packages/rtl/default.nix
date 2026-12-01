# Packaging adapted from fort-nix/nix-bitcoin commit 360e30fee.
# This local copy does not fetch or import nix-bitcoin.
{ lib
, stdenvNoCC
, nodejs_22
, nodejs-slim_22
, fetchNodeModules
, fetchurl
, makeWrapper
}:
let
  # RTL 0.15.18+ requires Node.js >= 22.23.5 in the 22.x series (November 2026
  # security releases). A host consuming the overlay may use a different
  # nixpkgs than this flake's pin.
  supportedNode = node:
    lib.versions.major node.version == "22" && lib.versionAtLeast node.version "22.23.5";
in
assert lib.assertMsg (supportedNode nodejs_22 && supportedNode nodejs-slim_22)
  "RTL requires Node.js 22.23.5 or newer in the 22.x series; update nixpkgs.";
let self = stdenvNoCC.mkDerivation {
  pname = "rtl";
  version = "0.15.18";

  src = fetchurl {
    url = "https://github.com/Ride-The-Lightning/RTL/archive/refs/tags/v${self.version}.tar.gz";
    hash = "sha256-dHW4NlZvOECM8a7+dghZgw078HsNOmZfW8kf4Fv8LXU=";
  };

  passthru = {
    nodejs = nodejs_22;
    nodejsRuntime = nodejs-slim_22;

    nodeModules = fetchNodeModules {
      inherit (self) src nodejs;
      # TODO-EXTERNAL: Remove `npmFlags` when no longer required
      # See: https://github.com/Ride-The-Lightning/RTL/issues/1182
      npmFlags = "--legacy-peer-deps";
      hash = "sha256-l5SOTCVpf7Wdk5ieBgr2dokMCxUTCq7TFr2ndP50xjE=";
    };
  };

  nativeBuildInputs = [
    makeWrapper
  ];

  phases = "unpackPhase patchPhase installPhase";

  # RTL 0.15.17 handles redirects into /rtl/ upstream.

  # `src` already contains the precompiled frontend and backend.
  # Copy all files required for packaging, like in
  # https://github.com/Ride-The-Lightning/RTL/blob/master/dockerfiles/Dockerfile
  installPhase = ''
    dest=$out/lib/node_modules/rtl
    mkdir -p $dest
    cp -r \
      rtl.js \
      package.json \
      frontend \
      backend \
      ${self.nodeModules}/lib/node_modules \
      $dest

    makeWrapper ${self.nodejsRuntime}/bin/node "$out/bin/rtl" \
      --add-flags "$dest/rtl.js"

    runHook postInstall
  '';

  meta = with lib; {
    description = "A web interface for LND, c-lightning and Eclair";
    homepage = "https://github.com/Ride-The-Lightning/RTL";
    license = licenses.mit;
    maintainers = with maintainers; [ nixbitcoin erikarvstedt ];
    platforms = platforms.unix;
  };
}; in self
