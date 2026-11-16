using FHMDDM, MAT, DataFrames, CSV
analysisname = "analysis_2023_07_03a_pericommitment"
analysis_output_path = "/mnt/cup/labs/brody/tzluo/analysis_data/"*analysisname*"/aggregate_resampled"
mkpath(analysis_output_path)
csvpath = "/mnt/cup/people/zhihaol/Documents/tzluo/analyses/analysis_2023_05_26b_recovery/options.csv"
df = DataFrames.DataFrame(CSV.File(csvpath))
df = df[df.fit_𝛃,:]
commitment_timesteps = read(matopen("/mnt/cup/labs/brody/tzluo/analysis_data/analysis_2023_06_30b_pericommitment/commitment_timesteps.mat"))
commitment_timesteps = commitment_timesteps["commitment_timesteps"]
trials = read(matopen("/mnt/cup/labs/brody/tzluo/analysis_data/analysis_2023_06_30b_pericommitment/trials.mat"))
trials = trials["trials"]
trials = FHMDDM.processtrials(Options(csvpath,1), trials, 1)
"""
"""
η = 1.0
D = 6
α = 1e-5
kfold = 10
commitmentthreshold = 0.8

"""
"""
randindices = randperm(length(trials))
nsplits = 10;
ntrials_per_split = floor(Int, length(trials)/nsplits)
for s = 1:nsplits
    subset = randindices[((s-1)*ntrials_per_split+1):(s*ntrials_per_split)];
    if s ==nsplits
        subset_shifted = randindices[1:ntrials_per_split];
    else
        subset_shifted = randindices[(s*ntrials_per_split+1):((s+1)*ntrials_per_split)];
    end
    model = FHMDDM.PericommitmentKernel(commitment_timesteps[subset], D, trials[subset_shifted]; η=η)
    cv = FHMDDM.PCPKCrossValidation(kfold, model)
    FHMDDM.crossvalidate!(cv; α=α)
    save(cv, joinpath(analysis_output_path, "aggregate_shuffled"*string(s)*".mat"))
end
