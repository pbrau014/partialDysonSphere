# Mathematical methods — current model

Authoritative within assumptions: valid mathematical outputs are theoretical working values, not measured hardware properties. All eleven supplied domains were screened.

| Domain | Applied or relevant disposition |
|---|---|
| Predictive statistics | Explicit bounded uniform priors for PV temperature; moments computed. No observed data for GLM/GAM, Kalman/particle filters, hierarchical Bayes, SDE or KDE fits. |
| Approximation | Scalar force root; Galerkin sine projection for membrane; truncation comparison. No need for saddle-point, MCMC or multiple-scale expansions in the reduced equations. |
| Interpolation/extrapolation | No defensible measured material or RF dataset for GP, splines, Padé or RKHS. Truncation refinement inspected; no Richardson extrapolation claimed because error order not established. |
| Macroscopic dynamics | Inverse-square gravity, optical momentum, geometry and radiative heat balance. Full N-body, MHD and wave/plasma coupling not solved. |
| Geometric integration | No integrated trajectory; symplectic, Lie-group and variational integration remain unevaluated. |
| High-dimensional algebra | Separable spectral membrane sum avoids a massive mesh. Krylov, multigrid and tensor network solution not justified for this reduced model. |
| Uncertainty and inverse problems | Fourth-order Legendre polynomial chaos; direct Gaussian quadrature crosscheck. Inverse resistor and capacitor sizing. No adjoint or data-driven inverse problem solved. |
| Optimization/control | Root of scalar force balance, inverse sizing against chosen constraints, integer partition. No global optimum or PMP/HJB controller claimed. |
| Model order reduction | Representative module and ideal mode analysis; no trained POD/DMD/Koopman model. |
| Multiscale | Equal-area module aggregation and sector bookkeeping; not a solved periodic cell or RG flow. |
| Nonlinear dynamics | Matched inverse-square radial cancellation implies two zero eigenvalues, so no asymptotic stability; no complete continuation or Lyapunov spectrum. |

Predictive temperature: independent uniform x,y in [-1,1]; irradiance and emissivity scaled by (1+0.05*x), (1+0.05*y). Compute Legendre projection using 24-point Gauss-Legendre quadrature in each dimension, total degree <=4. Direct second moment crosscheck. These are scenario priors, not fitted distributions. No data mining of obsolete archives or unobserved measurements. Missing physical information remains explicitly unidentified.
