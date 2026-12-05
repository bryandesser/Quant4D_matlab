function lambda = electronWavelength(kV)
%ELECTRONWAVELENGTH Relativistic electron wavelength in Å for an accelerating voltage in kV.
%
%   lambda = quant4d.electronWavelength(kV)
%
%   lambda = h c / sqrt(E (E + 2 m c^2)), E the kinetic energy in keV
%   (300 kV: 0.019687 Å; 200 kV: 0.025079 Å). Same constants as the Python version.

    arguments
        kV (1,1) double {mustBePositive, mustBeFinite}
    end
    hc_keV_A = 12.398419843320026;    % h c in keV Å
    mc2_keV = 510.99895000;           % electron rest energy in keV
    lambda = hc_keV_A / sqrt(kV * (kV + 2*mc2_keV));
end
