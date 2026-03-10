{
  perSystem = { pkgs, config, ... }:
    let
      opshin = pkgs.opshin.overridePythonAttrs (_: {
        version = "0.27.2";
        src = pkgs.fetchPypi {
          pname = "opshin";
          version = "0.27.2";
          hash = "sha256-ZNtnecKJv2sSyykXRppR+oSuHdue3U1rtcbIVQg/CsQ=";
        };
      });
    in
    {
      devShells.opshin-implementation = pkgs.mkShell {
        shellHook = config.pre-commit.installationScript;
        nativeBuildInputs = [
          opshin
          pkgs.xxd
        ];
      };

      packages = {
        opshin-compiler = opshin;

        opshin-implementation-compiled = pkgs.stdenv.mkDerivation {
          name = "opshin-implementation-compiled";
          src = ./.;

          nativeBuildInputs = [
            opshin
            pkgs.xxd
          ];

          enableParallelBuilding = true;
        };
      };
    };
}
