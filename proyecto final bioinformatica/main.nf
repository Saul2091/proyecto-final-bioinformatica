nextflow.enable.dsl=2

include { FASTP } from './modules/fastp'
include { ALIGN } from './modules/align'
include { VARIANTS } from './modules/variants'
include { ANNOTATE } from './modules/annotate'
include { ASSOCIATION } from './modules/association'

workflow {
    Channel.fromPath(params.samplesheet, checkIfExists: true)
        .splitCsv(header: true)
        .map { row -> tuple(row.sample.toString(), file(row.fastq_1), file(row.fastq_2)) }
        .set { reads_ch }

    ref_ch = Channel.value(file(params.reference, checkIfExists: true))
    FASTP(reads_ch)
    ALIGN(FASTP.out.reads, ref_ch)
    VARIANTS(ALIGN.out.bam, ref_ch)
    ANNOTATE(VARIANTS.out.vcf)

    if (params.gwas_prefix) {
        ASSOCIATION(
            Channel.value(file("${params.gwas_prefix}.pgen")),
            Channel.value(file("${params.gwas_prefix}.pvar")),
            Channel.value(file("${params.gwas_prefix}.psam")),
            Channel.value(file(params.phenotypes))
        )
    }
}
