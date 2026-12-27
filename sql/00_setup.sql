SET @@location = 'EU';

CREATE SCHEMA IF NOT EXISTS `blix-marketing-analysis.raw`
OPTIONS (location = 'EU');

CREATE SCHEMA IF NOT EXISTS `blix-marketing-analysis.staging`
OPTIONS (location = 'EU');

CREATE SCHEMA IF NOT EXISTS `blix-marketing-analysis.marts`
OPTIONS (location = 'EU');
