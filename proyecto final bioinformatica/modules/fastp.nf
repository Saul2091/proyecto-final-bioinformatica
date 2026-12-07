process FASTP {
    tag "$sample"
    publishDir "${params.outdir}/fastp", mode: 'copy'
    container 'quay.io/biocontainers/fastp:0.23.4--h5f740d0_0'
    input:
    tuple val(sample), path(read1), path(read2)
    output:
    tuple val(sample), path("${sample}_R1.trimmed.fastq.gz"), path("${sample}_R2.trimmed.fastq.gz"), emit: reads
    path "${sample}.fastp.html", emit: html
    path "${sample}.fastp.json", emit: json
    script:
    '''
    fastp --in1 ${read1} --in2 ${read2} \
      --out1 ${sample}_R1.trimmed.fastq.gz --out2 ${sample}_R2.trimmed.fastq.gz \
      --html ${sample}.fastp.html --json ${sample}.fastp.json --thread ${task.cpus}
    '''
}
