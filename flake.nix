
{
  description = "UVASIC reproducible EDA development environment";

  inputs = {
    librelane.url =
      "github:librelane/librelane/2ff4595bd57f4135ae3065e9e1618f717a1894b5";
  };

  outputs = { self, librelane }:
    let
      system = "x86_64-linux";
      pkgs = librelane.legacyPackages.${system};

      verificationPackages = ps: with ps; [
        cocotb
        pytest
      ];

      rtlTools = with pkgs; [
        git
        gnumake
        verilator
        iverilog
        verible
        gtkwave
        graphviz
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
