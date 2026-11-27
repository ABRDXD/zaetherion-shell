"""Physical constants and the student plan's units (STUDENT_PLAN S3), read by core/inline.py.

Data only. Constants are CODATA 2018 (exact where the SI defines them so); the Sun is the IAU 2015 nominal values;
the astronomical unit, the parsec and the light year are the IAU's definitions; `yr` is the Julian year (the one the
light year is built on). Everything is in SI, so `G*Msun/AU^2` is a plain sum in m/s².

Without this module the calc and the conversions work as before, without constants or the units below.
"""
from __future__ import annotations

import math

_C = 299_792_458.0
_H = 6.626_070_15e-34
_HBAR = _H / (2 * math.pi)
_KB = 1.380_649e-23
_NA = 6.022_140_76e23
_QE = 1.602_176_634e-19
_AU = 149_597_870_700.0
_JULIAN_YEAR = 365.25 * 86400
_LSUN = 3.828e26

# Symbol (case matters: G is not g) → (value, unit, name, exact).
CONSTANTS = {
    "c": (_C, "m/s", "speed of light", True),
    "G": (6.674_30e-11, "m³ kg⁻¹ s⁻²", "gravitational constant", False),
    "h": (_H, "J s", "Planck constant", True),
    "hbar": (_HBAR, "J s", "reduced Planck constant", True),
    "kB": (_KB, "J/K", "Boltzmann constant", True),
    "NA": (_NA, "mol⁻¹", "Avogadro constant", True),
    # `e` stays Euler's number in a sum (as before S3), so the charge is `qe`.
    "qe": (_QE, "C", "elementary charge", True),
    "me": (9.109_383_701_5e-31, "kg", "electron mass", False),
    "mp": (1.672_621_923_69e-27, "kg", "proton mass", False),
    "eps0": (8.854_187_812_8e-12, "F/m", "vacuum permittivity", False),
    "mu0": (1.256_637_062_12e-6, "N/A²", "vacuum permeability", False),
    "sigma": (math.pi ** 2 * _KB ** 4 / (60 * _HBAR ** 3 * _C ** 2), "W m⁻² K⁻⁴", "Stefan–Boltzmann constant", True),
    "R": (_NA * _KB, "J mol⁻¹ K⁻¹", "molar gas constant", True),
    "g": (9.806_65, "m/s²", "standard gravity", True),
    "Msun": (1.988_47e30, "kg", "solar mass", False),
    "Rsun": (6.957e8, "m", "solar radius (nominal)", False),
    "Lsun": (_LSUN, "W", "solar luminosity (nominal)", False),
    "AU": (_AU, "m", "astronomical unit", True),
    "pc": (_AU * 648_000 / math.pi, "m", "parsec", True),
    "ly": (_C * _JULIAN_YEAR, "m", "light year", True),
    "yr": (_JULIAN_YEAR, "s", "Julian year", True),
}

# Dimension → unit → (factor to the dimension's base unit, the names it answers to), merged into core/inline.py's
# tables. Names are matched without case, so a unit whose lower case is another's (meV and MeV, mW and MW) is left out.
UNITS = {
    "length": {"nm": (1e-9, "nanometre nanometer nanometres nanometers"),
               "µm": (1e-6, "um micrometre micrometer micrometres micrometers micron microns"),
               "Å": (1e-10, "angstrom angstroms ångström"),
               "AU": (_AU, "astronomicalunit astronomicalunits"),
               "ly": (CONSTANTS["ly"][0], "lightyear lightyears light-year light-years"),
               "pc": (CONSTANTS["pc"][0], "parsec parsecs"),
               "kpc": (CONSTANTS["pc"][0] * 1e3, "kiloparsec kiloparsecs"),
               "Mpc": (CONSTANTS["pc"][0] * 1e6, "megaparsec megaparsecs")},
    "mass": {"M☉": (CONSTANTS["Msun"][0], "msun solarmass solarmasses")},
    "energy": {"J": (1.0, "joule joules"), "kJ": (1e3, "kilojoule kilojoules"),
               "eV": (_QE, "electronvolt electronvolts"), "keV": (_QE * 1e3, ""), "MeV": (_QE * 1e6, ""),
               "GeV": (_QE * 1e9, ""), "erg": (1e-7, "ergs"), "cal": (4.184, "calorie calories"),
               "kcal": (4184.0, "kilocalorie kilocalories"), "kWh": (3.6e6, "")},
    "power": {"W": (1.0, "watt watts"), "kW": (1e3, "kilowatt kilowatts"), "erg/s": (1e-7, "erg/sec"),
              "L☉": (_LSUN, "lsun solarluminosity solarluminosities")},
    "flux density": {"W m⁻² Hz⁻¹": (1.0, "w/m2/hz w/m²/hz"), "Jy": (1e-26, "jansky janskys"),
                     "mJy": (1e-29, "millijansky millijanskys"), "µJy": (1e-32, "ujy microjansky microjanskys")},
}
# Words a unit's name may start with before a space ("solar mass", "light year"), beside "fl oz".
UNIT_PREFIXES = ("solar", "light", "astronomical")
