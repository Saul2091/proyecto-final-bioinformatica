process VARIANTS {
    tag "$sample"
    publishDir "${params.outdir}/variants", mode: 'copy'
    container 'quay.io/biocontainers/bcftools:1.19--h8b25389_0'
    input:
    tuple val(sample), path(bam), path(bai)
    path reference
    output:
    path "${sample}.filtered.vcf.gz", emit: vcf
    script:
    '''
    bcftools mpileup -Ou -f ${reference} ${bam} | \
      bcftools call -mv -Oz -o ${sample}.raw.vcf.gz
    bcftools index ${sample}.raw.vcf.gz
    bcftools filter -i 'QUAL>=${params.min_qual} && FORMAT/DP>=${params.min_dp}' \
      ${sample}.raw.vcf.gz -Oz -o ${sample}.filtered.vcf.gz
    bcftools index ${sample}.filtered.vcf.gz
    '''
}
