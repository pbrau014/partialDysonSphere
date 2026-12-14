(* Polar Collector | Current theoretical model | 2026-11-30
   Companion: Polar_Collector_Primary.pdf, chapters P0-P5.
   SI units unless otherwise identified. Phase output ports are sole inputs
   to the next phase. A tagged audit records local results for reporting only;
   audit values are never read by a downstream phase. No external datasets.
   Each RunPole call creates fresh lexical scope; no shared mutable state.
   Conditional values are not measured hardware properties or performance.
   See Equation_Register.csv and Variable_Register.csv for cross-references. *)
ClearAll[Phase0, RunPole];
(* P0-E01: symbolic irradiance, PDF P0. No substitutions at this stage.
   Pure function takes luminosity and radius; it is the single phase output. *)
Phase0[] := Function[{luminosity, radius}, luminosity/(4 Pi radius^2)];
RunPole[id_Integer] := Module[
 {p1, p2, p3, p4, phase2A, phase2B, phase2C, out0, out1, out2, out3, out4,
  au = 149597870700, lum = 3828 10^23, c = 299792458,
  sb = 5670374419/10^17, mu = 132712440018 10^9,
  distanceAU = 3/10, radius = 25000000, sag = 9825653/1000,
  nominalArea = 10000, sectors = 999, pvFraction = 25497121/10^11,
  n, emit, audit},
 (* Shared immutable design definitions are declared locally for this pole.
    Module count is a phase-local derivation from the declared geometry;
    Phase 2 uses the same design declaration, not Phase 1 audit state. *)
 n = Ceiling[Pi radius^2/nominalArea];
 emit[phase_, data_] := Sow[<|"Phase" -> phase, "Data" -> data|>, "audit"];
 (* P1-E01...E08. PDF P1: solar sheet, geometry, power, mechanics, thermal.
    Surface-equivalent area is not projected area. PV is modeled sun-facing.
    Material/optical coefficients are trial inputs, not measured properties.
    Scalar trim neglects thermal recoil and attachment deformation. *)
 p1[irr_] := Module[{r, s, g, area, baseRadius, curvature, q, k, eta = 4/25,
   ap = 7/10, ep = 101/100, rs = 74/100, rd = 12/100, ar = 14/100,
   er = 1/5, rho = 2700, thick = 5/10^8, pvkg = 1/25, pva, mirror, pg,
   f, f0, mass, angle, x, foil, pvm, pressure, membrane, coeff, tension,
   temp, mean, sd, directSD, pc, u, v, eps = 1/20, tempK = 27315/100,
   pvlim = 400, span = 10, deflection = 1/20},
  r = distanceAU au; s = N[irr[lum, r], 25]; g = N[mu/r^2, 25];
  area = N[Pi radius^2, 25]; baseRadius = Sqrt[radius^2-sag^2];
  curvature = radius^2/(2 sag); {q,k} = QuotientRemainder[n,sectors];
  pva = area pvFraction; mirror = area-pva; pg = s pva eta;
  (* P1-E05: ideal momentum coefficient; root of scalar radial balance. *)
  f[t_?NumericQ] := s/c (mirror ((1-rs) Cos[t]+2 rd/3 Cos[t]^2+
                         2 rs Cos[t]^3)+pva (2-ap));
  f0 = f[0]; mass = (9/10) f0/g;
  angle = x /. FindRoot[f[x] == mass g, {x, 28/100}, WorkingPrecision -> 20];
  foil = mirror rho thick; pvm = pva pvkg; pressure = (1+rs+2 rd/3) s/c;
  (* P1-E07: sine Galerkin series at the center of a fixed-edge square.
     Only foil inertia and uniform load are included. *)
  membrane[m_Integer] := N[Sum[16 Sin[i Pi/2] Sin[j Pi/2]/
                (Pi^4 i j (i^2+j^2)),{i,1,m,2},{j,1,m,2}],20];
  coeff = membrane /@ {9,31,101}; tension = Last[coeff] pressure span^2/deflection;
  (* P1-E08: independent uniform +/-5% illustrative priors, not measured.
     Project Legendre coefficients of the temperature on total degree <=4.
     Factorized quadrature avoids a two-dimensional numerical integration.
     The exact separability is also used for independent variance. *)
  temp = (s ap/(sb ep))^(1/4);
  pc = Flatten[Table[With[{ii=i,jj=j},
       {ii,jj,(2 ii+1)(2 jj+1) temp/4
       NIntegrate[(1+eps u)^(1/4) LegendreP[ii,u],{u,-1,1}]
       NIntegrate[(1+eps v)^(-1/4) LegendreP[jj,v],{v,-1,1}]}],
       {i,0,4},{j,0,4-i}],1];
  mean = pc[[1,3]]-tempK;
  sd = Sqrt[Total[(#[[3]]^2/((2 #[[1]]+1)(2 #[[2]]+1)))& /@ Rest[pc]]];
  directSD = Sqrt[temp^2/4 NIntegrate[(1+eps u)^(1/2),{u,-1,1}]
            NIntegrate[(1+eps v)^(-1/2),{v,-1,1}]-(mean+tempK)^2];
  emit[1,<|"SolarLuminosity"->lum,"AU"->au,"LightSpeed"->c,"StefanBoltzmann"->sb,
   "SolarMu"->mu,"DistanceAU"->distanceAU,"Distance"->r,"Irradiance"->s,"Gravity"->g,
   "EquivalentRadius"->radius,"Sag"->sag,"SheetArea"->area,"CapBaseRadius"->baseRadius,
   "CurvatureRadius"->curvature,"NominalModuleArea"->nominalArea,"Modules"->n,
   "ModuleArea"->area/n,"Sectors"->sectors,"SectorSmallModules"->q,"SectorLargeCount"->k,
   "PVFraction"->pvFraction,"PVEfficiency"->eta,"PVAbsorptance"->ap,"PVEmissivitySum"->ep,
   "PVArea"->pva,"GeneratedPower"->pg,"PVAreaPerModule"->pva/n,
   "PVHeatOperating"->(ap-eta)s pva,"PVHeatInhibited"->ap s pva,
   "PVTempOperating"->(s(ap-eta)/(sb ep))^(1/4)-tempK,"PVTempInhibited"->temp-tempK,
   "PVLimit"->pvlim,"PVMinDistanceAU"->Sqrt[lum/(4 Pi sb ep (pvlim+tempK)^4/ap)]/au,
   "Specular"->rs,"Diffuse"->rd,"ReflectorAbsorptance"->ar,"ReflectorEmissionSum"->er,
   "AluminumDensity"->rho,"FoilThickness"->thick,"PVArealMass"->pvkg,"HeadOnForce"->f0,
   "MassFraction"->9/10,"TargetMass"->mass,"TrimAngle"->angle 180/Pi,
   "RadialResidual"->f[angle]-mass g,"ProjectedArea"->mirror Cos[angle]+pva,
   "ReflectorTemp"->(ar s Cos[angle]/(er sb))^(1/4)-tempK,"FoilMass"->foil,"PVMass"->pvm,
   "RemainingSheetMass"->mass-foil-pvm,"ThermalRecoilBound"->2 ar s mirror Cos[angle]/(3 c mass g),
   "MembraneSpan"->span,"MembraneDeflection"->deflection,"HeadOnPressure"->pressure,
   "Galerkin9"->coeff[[1]],"Galerkin31"->coeff[[2]],"Galerkin101"->coeff[[3]],
   "MembraneTension"->tension,"MembraneStress"->tension/thick,
   "MembraneFirstMode"->Sqrt[tension/(rho thick)]/(Sqrt[2] span),"PVUncertaintyHalfWidth"->eps,
   "PVPredictedMean"->mean,"PVPredictedSD"->sd,"PVQuadratureSD"->directSD,
   "PVBoundLow"->temp ((1-eps)/(1+eps))^(1/4)-tempK,
   "PVBoundHigh"->temp ((1+eps)/(1-eps))^(1/4)-tempK,"RadialEigenvalue"->0|>];
  pg];
 (* P2-E01: first resistor in a passive series-shunt-series ladder.
    Input is per-pole source power; source voltage and loss fractions are
    explicit design assumptions, not inferred from power alone. *)
 phase2A[power_] := Module[{voltage=400, frac1=1/20, frac2=19/400, current, rt},
  current=power/(n voltage); rt=voltage/current;
  <|"Power"->power,"SourceVoltage"->voltage,"ModuleCurrent"->current,
    "R1LossFraction"->frac1,"R2LossFraction"->frac2,"R1"->rt frac1,
    "R2"->rt frac2,"LoadR"->rt (1-frac1-frac2),"CapNodeV"->voltage-current rt frac1|>];
 (* P2-E02: capacitor is shunt-connected; at DC no ideal current flows.
    Bidirectional reserve is sized at the actual 380 V node; asymmetrical
    bounds use the smaller energy margin. No claim of real capacitor mass. *)
 phase2B[a_] := Module[{lo=300,hi=400,dt=1/1000,v=a["CapNodeV"],i=a["ModuleCurrent"],cap},
  cap=2 i v dt/Min[hi^2-v^2,v^2-lo^2];
  Join[a,<|"BufferLow"->lo,"BufferHigh"->hi,"BufferTime"->dt,"Capacitance"->cap,
    "CapEnergy"->cap v^2/2,"CapReserveCharge"->cap (hi^2-v^2)/2,
    "CapReserveDischarge"->cap (v^2-lo^2)/2,
    "CapTimeConstant"->cap/(1/a["R1"]+1/(a["R2"]+a["LoadR"])),"Capacitors"->n|>]];
 (* P2-E03, E04: steady power and thermal accounting; actual high voltage
    conversion, distributed conductor and protection equipment unresolved. *)
 phase2C[a_] := Module[{i=a["ModuleCurrent"],h1,h2,dc,area,temp=100,view=81/100,massDensity=1/10},
  h1=n i^2 a["R1"];h2=n i^2 a["R2"];dc=n i^2 a["LoadR"];
  area=(h1+h2)/(view sb (temp+27315/100)^4);
  Join[a,<|"LoadV"->i a["LoadR"],"R1Heat"->h1,"R2Heat"->h2,"ConditionedPower"->dc,
    "ConditioningEfficiency"->dc/a["Power"],"EnergyResidual"->a["Power"]-h1-h2-dc,
    "ConditioningSpecificPower"->20000,"ConditioningMass"->a["Power"]/20000,
    "CircuitRadiatorTemp"->temp,"CircuitRadiationFactor"->view,"CircuitRadiatorArea"->area,
    "CircuitRadiatorArealMass"->massDensity,"CircuitRadiatorMass"->area massDensity|>]];
 p2[power_] := Module[{a,b,d},a=phase2A[power];b=phase2B[a];d=phase2C[b];
  emit[2,KeyDrop[d,"Power"]];d["ConditionedPower"]];
 (* P3-E01..E04: conditional energy-conversion envelope only.
    Single device target count is inherited as a tentative design target,
    not a solved count. Power does not establish voltage, frequency, cavity
    operation, stability, or single-device capacity. No beam configuration. *)
 p3[power_] := Module[{eta=9/10,rf,heat,count=155844,temp=350,view=81/100,load=700,flux,area,density=1/2},
  rf=eta power;heat=(1-eta)power;flux=view sb (temp+27315/100)^4-load;area=heat/flux;
  emit[3,<|"RFEfficiency"->eta,"RFEnvelope"->rf,"RFHeat"->heat,"MagnetronTargets"->count,
   "MeanRFPerTarget"->rf/count,"MeanDCPerTarget"->power/count,"EnergyResidualRF"->power-rf-heat,
   "RFRadiatorTemp"->temp,"RFRadiationFactor"->view,"RFAbsorbedLoad"->load,"RFNetRadiatingFlux"->flux,
   "RFRadiatorArea"->area,"RFRadiatorArealMass"->density,"RFRadiatorMass"->area density,
   "RFSpecificPower"->1000,"RFEquipmentMass"->rf/1000,
   "DistributionVoltageTarget"->1000000,"FeederMassAllowancePerModule"->2,
   "OtherElectricalAllowancePerModule"->1,"BufferProtectionAllowancePerModule"->1/10,
   "ControlAllowancePerModule"->1/10,"VerifiedIndividualCapacity"->Missing["Unidentified"],
   "ActualMagnetronCount"->Missing["Unidentified"],"Spectrum"->Missing["Unidentified"]|>];
  <|"EmittedPowerW"->rf,"Spectrum"->Missing["Unidentified"],"Field"->Missing["Unidentified"],
    "Evidence"->"Conditional energy envelope only"|>];
 (* P4-E01..E02: nominal geometry and conservation bounds, not beam design.
    No terrestrial targeting, focusing, aperture or operational settings.
    The upper bound is emitted power, not achievable or accepted power. *)
 p4[radiation_Association] := Module[{earth=1,d,delay,upper=radiation["EmittedPowerW"],a},
  d=au Sqrt[earth^2+distanceAU^2];delay=d/c;
  a=<|"EarthOrbitAU"->earth,"PropagationDistance"->d,"LightTime"->delay,"ArrivalLower"->0,
    "ArrivalUpper"->upper,"TransferFraction"->Missing["Unidentified"],
    "ReceivedPower"->Missing["Unidentified"],"SafeAcceptedPower"->Missing["Unidentified"]|>;
  emit[4,a];a];
 (* The following is the only phase execution chain. Phase 5 not started. *)
 audit=Reap[out0=Phase0[];out1=p1[out0];out2=p2[out1];out3=p3[out2];out4=p4[out3];out4,"audit"];
 (* Post-chain reporting only: a mass ledger check across phases. No feedback
    or implicit inputs to phase functions. It is not a completed hardware BOM. *)
 With[{d=Join@@(#["Data"]& /@ First[audit[[2]]])},
  With[{remaining=d["TargetMass"]-d["FoilMass"]-d["PVMass"]-d["ConditioningMass"]-d["CircuitRadiatorMass"]-d["RFRadiatorMass"]-d["RFEquipmentMass"]},
  <|"Pole"->id,"Phase0"->out0,"Phase1"->out1,"Phase2"->out2,"Phase3"->out3,"Phase4"->out4,
    "Audit"->Join[d,<|"ResidualMassBeforeUnknowns"->remaining,
      "RemainingConditionalAllocation"->remaining-n (d["FeederMassAllowancePerModule"]+d["OtherElectricalAllowancePerModule"]+d["BufferProtectionAllowancePerModule"]+d["ControlAllowancePerModule"])|>]|>]]
 ];
(* Independent nominal calls. Combined reporting is not a phase input. *)
pole1Result = RunPole[1]; pole2Result = RunPole[2];
Print["Pole 1: ",pole1Result]; Print["Pole 2: ",pole2Result];
(* P5: Future Earth reception/distribution. No calculations or design. *)
