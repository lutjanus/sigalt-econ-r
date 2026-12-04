args <- commandArgs(TRUE)
if (!length(args)) stop("usage: Rscript montecarlo.R config.yaml [n]")
suppressMessages(library(sigaltEcon))
print(montecarlo_report(args[1], if (length(args) > 1) as.integer(args[2]) else NULL))
