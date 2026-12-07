process ANNOTATE {
    publishDir "${params.outdir}/annotation", mode: 'copy'
    container 'quay.io/biocontainers/snpeff:5.2--hdfd78af_1'
    input:
    path vcf
    output:
    path "*.annotated.vcf", emit: annotated
    script:
    '''
    # La base SnpEff para la versión de referencia debe estar disponible en el contenedor.
    snpEff -v ${params.snpeff_db} ${vcf} > ${vcf.baseName}.annotated.vcf
    '''
}
