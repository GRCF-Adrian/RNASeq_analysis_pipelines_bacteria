#!/usr/bin/env sh
# run_gen.v2.sh
# RNAseq analysis
# Version 1.2
# Author: Tuo Zhang
# Date: 04/11/2019
# NEW: modified for running on gc5
# 

# Tools
fastqc=/data/gc-core/yit2001/Softwares/FastQC/fastqc
cutadapt=cutadapt
star=/data/gc-core/yit2001/Softwares/STAR-2.5.2b/bin/Linux_x86_64_static/STAR
picard=/data/gc-core/yit2001/Softwares/picard-tools-1.110
java=java
cufflinks=/data/gc-core/yit2001/Softwares/cufflinks-2.1.1.Linux_x86_64/cufflinks
#python=python
RSeQCsrc=/data/gc-core/yit2001/Softwares/RSeQC-2.6.2/scripts
bowtie2bin=/data/gc-core/yit2001/Softwares/miniconda2/envs/cutruntools/bin
samtoolsbin=/data/gc-core/yit2001/Softwares/miniconda2/envs/cutruntools/bin
# Working directories
workdir=/data/gc-core/yit2001/RNASeq/***

# Source directory
srcdir=/data/gc-core/yit2001/pipelines/RNASeq/grcf_star/src/phase1

# Sequencing type: SR(1) or PE(2)
exp=2

# CPU
cpu=8

# memory for java
mem=8g


# Analysis folders
qcdir=QC
fastqdir=fastq
outdir=bam_out
cuffdir=cufflinks_out_v2
bamqcdir=bamQC
logdir=logs

# Trimming parameters
trim=T
minlen=25
qscore=10
overlap=5
adapter3=AGATCGGAAGAGCACACGTCTGAACTCCAGTCAC
adapter5=AGATCGGAAGAGCGTCGTGTAGGGAAAGAGTGT


# parameters for Tophat2
#refseq=/data/gc-core/yit2001/RNASeq/reference/M_tuberculosis_H37Rv/TB_H37RvMA/source/TB_H37RvMA.fasta
refseq=/data/gc-core/yit2001/RNASeq/reference/Ecoli_K-12_MG1655/source/EColi_NC_000913.3.fasta
#libtype=fr-unstranded
libtype=fr-firststrand
#libtype=fr-secondstrand

# parameters for STAR
#seedLmax=30
genomebuild=/data/gc-core/yit2001/RNASeq/reference/Ecoli_K-12_MG1655/indexed/Ecoli_K-12
#genomebuild=/data/gc-core/yit2001/RNASeq/reference/M_tuberculosis_H37Rv/TB_H37RvMA/indexed/Bowtie2Index/TB_H37RvMA
# parameters for RSeQC
#RSeQCdb=/data/gc-core/yit2001/Softwares/RSeQC-2.6.2/db

# parameters for cufflinks
#refgtf=/data/gc-core/yit2001/RNASeq/reference/M_tuberculosis_H37Rv/TB_H37RvMA/source/TB_H37RvMA.Rv_name.gtf
refgtf=/data/gc-core/yit2001/RNASeq/reference/Ecoli_K-12_MG1655/source/EColi_NC_000913.3.gtf

# for PE data only
readlen=51

cd ${workdir}

for folder in `ls -d Sample_*`
#for folder in Sample_B1
do
	smp=${folder#Sample_}
	echo Sample_${smp}
	cd ${workdir}/Sample_${smp}/
	
        # Copy codes
	cp ${srcdir}/qc_v2.sh ./
	cp ${srcdir}/prepare_fastq.sh ./
	
        # Create log folders
	if [ ! -d ${logdir} ]
	then
		mkdir ${logdir}
	fi
       
         if [ ! -d ${outdir} ]
        then
               mkdir ${outdir}
        fi
	# QC on raw fastq files
	sh qc_v2.sh ${smp} ${qcdir} ${fastqc} ${cpu} >${logdir}/qc_v2.log 2>&1
	# Clean fastq reads for alignment
	sh prepare_fastq.sh ${smp} ${exp} ${trim} ${fastqdir} ${minlen} ${qscore} ${logdir} ${cpu} ${cutadapt} ${overlap} ${adapter3} ${adapter5} ${fastqc} >${logdir}/prepare_fastq.log 2>&1

	# Align reads using bowtie2
       ($bowtie2bin/bowtie2 -p 2  --phred33 -x ${genomebuild} -1 ${fastqdir}/${smp}_R1.phred33.fastq -2 ${fastqdir}/${smp}_R2.phred33.fastq) 2> ${logdir}/${smp}.bowtie2.log | $samtoolsbin/samtools view -bS - > ${outdir}/${smp}_aligned_reads.bam	
        samtools flagstat ${outdir}/${smp}_aligned_reads.bam >stat.bam.all 

	# clean fastq
#	rm ${fastqdir}/*.fastq
done

echo "All complete!"

