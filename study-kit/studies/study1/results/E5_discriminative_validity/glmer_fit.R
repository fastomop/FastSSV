
suppressPackageStartupMessages(library(lme4))
d <- read.csv(commandArgs(trailingOnly = TRUE)[1])
d$corpus <- relevel(factor(d$corpus), ref = "expert")
m <- glmer(outcome ~ corpus + (1 | cluster), data = d, family = binomial,
           control = glmerControl(optimizer = "bobyqa"))
s <- summary(m)
co <- s$coefficients["corpusagent", ]
or <- exp(co["Estimate"]); lo <- exp(co["Estimate"] - 1.96 * co["Std. Error"])
hi <- exp(co["Estimate"] + 1.96 * co["Std. Error"])
cat(sprintf("OR_agent_vs_expert %.4f CI95 [%.4f, %.4f] p %.3g\n",
            or, lo, hi, co["Pr(>|z|)"]))
cat(sprintf("random_intercept_sd %.4f n_obs %d n_clusters %d\n",
            attr(s$varcor$cluster, "stddev"), nrow(d), length(unique(d$cluster))))
capture.output(s, file = file.path(dirname(commandArgs(trailingOnly = TRUE)[1]),
                                   "glmer_summary.txt"))
