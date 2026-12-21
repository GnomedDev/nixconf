{
  python3,
  predbatSrc,
  applyPatches,
  python3Packages,
  writeShellApplication,
  ...
}:
let
  pythonEnv = python3.buildEnv.override {
    extraLibs = with python3Packages; [
      pyyaml
      pytz
      aiohttp
      aiofiles
    ];
  };
  patchedSrc = applyPatches {
    name = "predbat-patched";
    src = predbatSrc;
    patches = [ ./predbat/unfuck.patch ];
  };
in
writeShellApplication {
  name = "predbat";
  runtimeInputs = [ pythonEnv ];
  text = ''
    cd "$(mktemp -d)"
    python3 ${patchedSrc}/apps/predbat/hass.py
  '';
}
