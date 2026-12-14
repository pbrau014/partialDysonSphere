# Verification evidence — 2026-11-30

## Executed
- Independent Python/NumPy/SciPy calculations for each nominal pole: analytic expressions, bracketed force root, spectral series, 24x24 quadrature and degree-four Legendre projection.
- Remote Wolfram Language evaluator executed an independently expressed subset for both poles: flux, exact integer count (reported numerically), gross and conditioned power, mass, scalar trim, capacitor, RF balance, temperature mean/direct variance, membrane coefficient, propagation time.
- Compared 13 numerical quantities against remote outputs at relative tolerance 2e-10, absolute 1e-10. All passed.
- Sector partition, optical fraction closure, phase energy residuals, force residual, bidirectional buffer reserve, PCE vs direct quadrature, nonnegative conditional arrival bounds and independent nominal results checked.
- Register: 133 unique identifiers/variables; 19 equation entries; all nonblank equation references resolved and all numeric-register variable names located in WL source. Lexical delimiters balanced after stripping comments/strings. This is not a WL parser or full execution.

## Residuals and selected results (per pole)
- Passive DC energy residual: 0.25 W (relative 2.06e-16).
- RF accounting residual: 0.0156 W (relative 1.43e-17).
- Scalar radial residual: 0 N.
- Spectral coefficients m=9,31,101: 0.0737953778606, 0.073667458605, 0.0736714749664. Convergence observed; not a certified error bound.
- PCE SD 6.69657008037 deg C; direct quadrature SD 6.69657008037 deg C.
- Nominal cap node 380 V; reserve charge/discharge 5.8614284/20.439853 J.

## Not executed / limitations
Local native Mathematica executable not found; the full saved WL file was not run. Remote subset output is not a test of file loading, the full interface chain or every emitted field. No independent physical measurements, hardware, complete coupled trajectories, full electromagnetic model, actual transmission efficiency or receiver acceptance verified. Statistical priors are illustrative. No claims of full scientific closure or human review.

## Scientific references
IAU 2015 Resolution B3, nominal luminosity: https://www.iau.org/static/resolutions/IAU2015_English.pdf
NIST CODATA speed of light: https://physics.nist.gov/cuu/Constants/Value/c.html
NIST CODATA Stefan-Boltzmann: https://physics.nist.gov/cgi-bin/cuu/Value?sigma
Wolfram numeric methods: https://reference.wolfram.com/language/tutorial/NumericalCalculations.html ; https://reference.wolfram.com/language/ref/FindRoot.html ; https://reference.wolfram.com/language/ref/NIntegrate.html

## Presentation and package audit
- All 19 PDF pages rendered at 100 dpi, inspected in contact sheets for page layout, and checked for in-page text bounds and nonempty content. All 133 variable identifiers and 19 equation identifiers found in extracted text. An orphan-page issue was corrected and final PDF re-rendered. This is not individual full-resolution certification.
- Nine current files packaged; archive CRC and byte-for-byte member comparison verified at packaging. No prior source files or archives included.
