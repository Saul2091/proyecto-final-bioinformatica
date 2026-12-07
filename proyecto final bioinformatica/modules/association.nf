process ASSOCIATION {
    tag 'PLINK2 PCA and GWAS'
    publishDir "${params.outdir}/association", mode: 'copy'
    container 'quay.io/biocontainers/plink2:2.00a5.10--h2a7f0c9_0'
    input:
    path pgen
    path pvar
    path psam
    path phenotypes
    output:
    path "yeast_pca.*", emit: pca
    path "yeast_gwas.*", emit: gwas
    script:
    '''
    plink2 --pfile ${pgen.simpleName} --allow-extra-chr --pca 10 --out yeast_pca
    plink2 --pfile ${pgen.simpleName} --allow-extra-chr \
      --pheno ${phenotypes} --pheno-name trait --glm hide-covar --out yeast_gwas
    '''
}
