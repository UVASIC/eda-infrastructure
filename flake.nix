
{
  description = "UVASIC reproducible EDA development environment";

  inputs = {
    librelane.url =
      "github:librelane/librelane/2ff4595bd57f4135ae3065e9e1618f717a1894b5";

    verible-nixpkgs.url =
      "github:NixOS/nixpkgs/a909f97e59e8ac410e99b9e890dcd5a51810ed72";
  };

  outputs = { self, librelane, verible-nixpkgs }:
    let
      system = "aarch64-darwin";
      pkgs = librelane.legacyPackages.${system};

      veriblePkgs = import verible-nixpkgs {
        inherit system;
      };

      verible = veriblePkgs.verible.overrideAttrs (old: {
        bazelFlags = old.bazelFlags ++ [ "--features=-layering_check" ];
      });

      verificationPackages = ps: with ps; [
        cocotb
        pytest
      ];

      rtlTools = with pkgs; [
        git
        gnumake
        verilator
        iverilog
        gtkwave
        graphviz
        verible
      ];

      rtlShell = pkgs.mkShell {
        packages = rtlTools ++ [
          (pkgs.python3.withPackages verificationPackages)
        ];
      };

      asicShell = pkgs.librelane-shell.override {
        extra-packages = rtlTools ++ [
          pkgs.stdenv.cc
        ];

        extra-python-packages = verificationPackages;
      };

    in {
      devShells.${system} = {
        default = rtlShell;
        rtl = rtlShell;
        asic = asicShell;
      };
    };
}
