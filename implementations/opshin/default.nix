{
  perSystem = { pkgs, config, ... }:
    let
      replacePythonDeps =
        deps: replacements:
        map (pkg: replacements.${pkg.pname} or pkg) deps;

      python = pkgs.python3.override {
        packageOverrides = final: prev: {
          pycardano = prev.pycardano.overridePythonAttrs (_: {
            doCheck = false;
          });

          pyblst = prev.buildPythonPackage rec {
            pname = "pyblst";
            version = "0.3.14";
            format = "wheel";
            src =
              let
                wheel =
                  {
                    aarch64-darwin = {
                      url = "https://files.pythonhosted.org/packages/34/fd/6ed5c5e7ae05af41abab4e290d515f05d6b15ebfab0ef697e05ab98ac5da/pyblst-0.3.14-cp313-cp313-macosx_11_0_arm64.whl";
                      hash = "sha256-/Atw1M8wN0QaMfxhift/Vyd+yb5DNywmEQIpFyHkZPI=";
                    };
                    x86_64-darwin = {
                      url = "https://files.pythonhosted.org/packages/44/d8/ec0ef19be91fe0d02c8332b3e1d5da0e3cd77d874ec2ad3f4c594c16eed8/pyblst-0.3.14-cp313-cp313-macosx_10_12_x86_64.whl";
                      hash = "sha256-2j4BwBgI2NeEuQjIdwwz0SgdKTA+bg9+n+OnMO0We8I=";
                    };
                    aarch64-linux = {
                      url = "https://files.pythonhosted.org/packages/c5/23/7cc8923dbe6dfed87f5192793ee3f60840ed71cd122ed113cffdcaf1ff7e/pyblst-0.3.14-cp313-cp313-manylinux_2_17_aarch64.manylinux2014_aarch64.whl";
                      hash = "sha256-eq0gTRdGMptANW9uT/f746xx3muVUy6HPckvpeJHKhc=";
                    };
                    x86_64-linux = {
                      url = "https://files.pythonhosted.org/packages/02/2c/44b22046a73a2d07578d90208991bd9e655ce403c92d8d89e3e1854cabab/pyblst-0.3.14-cp313-cp313-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
                      hash = "sha256-nsVhQwh9lbBMdfRbBLtGCerR0BLyTFcLTeqlZjkTG/w=";
                    };
                  }.${pkgs.stdenv.hostPlatform.system}
                    or (throw "Unsupported system for pyblst wheel: ${pkgs.stdenv.hostPlatform.system}");
              in
              pkgs.fetchurl wheel;
            dontCheckRuntimeDeps = true;
            doCheck = false;
          };

          uplc = prev.uplc.overridePythonAttrs (old: {
            version = "1.3.2";
            src = pkgs.fetchPypi {
              pname = "uplc";
              version = "1.3.2";
              hash = "sha256-Pc47rdK6FO3EHUNHH5yC3oO/4K0Fq62T+lueZQfn59g=";
            };
            dontCheckRuntimeDeps = true;
            nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ final.hatchling ];
            propagatedBuildInputs =
              replacePythonDeps (old.propagatedBuildInputs or [ ])
                {
                  pycardano = final.pycardano;
                }
              ++ [
                final.bitarray
                final.bitstring
                final.pyblst
                final.pycryptodome
                final.regex
              ];
          });

          pluthon = prev.pluthon.overridePythonAttrs (old: {
            version = "1.3.5";
            src = pkgs.fetchPypi {
              pname = "pluthon";
              version = "1.3.5";
              hash = "sha256-NDqx6ZK/ZyxRxUUidjX+xLJm8UWIIAyGf9vquTuto4o=";
            };
            dontCheckRuntimeDeps = true;
            nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ final.hatchling ];
            propagatedBuildInputs = replacePythonDeps (old.propagatedBuildInputs or [ ]) {
              uplc = final.uplc;
            };
          });

        };
      };
      opshin = pkgs.opshin.overridePythonAttrs (old: {
        version = "0.27.2";
        src = pkgs.fetchPypi {
          pname = "opshin";
          version = "0.27.2";
          hash = "sha256-ZNtnecKJv2sSyykXRppR+oSuHdue3U1rtcbIVQg/CsQ=";
        };
        dontCheckRuntimeDeps = true;
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ python.pkgs.hatchling ];
        propagatedBuildInputs = replacePythonDeps (old.propagatedBuildInputs or [ ])
          {
            pluthon = python.pkgs.pluthon;
            pycardano = python.pkgs.pycardano;
            uplc = python.pkgs.uplc;
          } ++ [ python.pkgs.pyblst ];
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
