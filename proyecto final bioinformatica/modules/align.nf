process ALIGN {
    tag "$sample"
    publishDir "${params.outdir}/alignment", mode: 'copy'
    container 'quay.io/biocontainers/samtools:1.19.2--h50ea8bc_1'
    input:
    tuple val(sample), path(read1), path(read2)
    path reference
    output:
    tuple val(sample), path("${sample}.sorted.bam"), path("${sample}.sorted.bam.bai"), emit: bam
    script:
    '''
    bwa index ${reference}
    bwa mem -t ${task.cpus} ${reference} ${read1} ${read2} | \
      samtools sort -@ ${task.cpus} -o ${sample}.sorted.bam
    samtools index ${sample}.sorted.bam
    '''
}
