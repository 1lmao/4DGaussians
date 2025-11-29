#!/usr/bin/env bash

workdir=$1
datatype=$2  # blender | hypernerf | llff

# 1) Convert your dataset to COLMAP format (scripts/hypernerf2colmap.py)
rm -rf $workdir/sparse_ $workdir/image_colmap
python scripts/"$datatype"2colmap.py $workdir

# 2) Prepare folders
rm -rf $workdir/colmap
mkdir -p $workdir/colmap/images
cp -r $workdir/image_colmap/* $workdir/colmap/images/

# 3) Feature extraction (safe SIFT)
colmap database_creator --database_path $workdir/colmap/database.db
colmap feature_extractor \
    --database_path $workdir/colmap/database.db \
    --image_path $workdir/colmap/images \
    --ImageReader.single_camera 1 \
    --SiftExtraction.max_num_features 8000 \
    --SiftExtraction.use_gpu 0

# 4) Matching
colmap exhaustive_matcher --database_path $workdir/colmap/database.db

# 5) Sparse reconstruction
mkdir -p $workdir/colmap/sparse
colmap mapper \
    --database_path $workdir/colmap/database.db \
    --image_path $workdir/colmap/images \
    --output_path $workdir/colmap/sparse

# 6) Convert to PLY
colmap model_converter \
    --input_path $workdir/colmap/sparse/0 \
    --output_path $workdir/colmap/sparse/0 \
    --output_type PLY
