{
  buildHomeAssistantComponent,
  home-assistant,
  myEnergiSrc,
}:
buildHomeAssistantComponent {
  owner = "CJNE";
  domain = "myenergi";
  version = myEnergiSrc.shortRev;

  src = myEnergiSrc;
  dependencies = [
    (
      let
        pname = "pymyenergi";
        version = "0.3.0";
        python3Packages = home-assistant.python3Packages;
      in
      python3Packages.buildPythonPackage {
        inherit pname version;
        pyproject = true;

        build-system = [ python3Packages.setuptools ];
        src = python3Packages.fetchPypi {
          inherit pname version;
          hash = "sha256-c+DjWBGh3ZItrvvlQ3wK3f5faKgYC6oKjQByvga8Oio=";
        };
        dependencies = with python3Packages; [
          httpx
          pycognito
        ];
      }
    )
  ];
}
