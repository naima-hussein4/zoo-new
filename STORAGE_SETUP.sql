-- =====================================================
-- SUPABASE STORAGE SETUP FOR ANIMAL IMAGES
-- =====================================================
-- Run this script in your Supabase SQL Editor
-- This creates the storage bucket and configures RLS policies
-- =====================================================

-- Create the storage bucket (via SQL - note: buckets are typically created via UI,
-- but we'll include RLS policies here which is essential)

-- First, let's enable RLS on storage.objects if not already enabled
ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Allow authenticated users to upload animal images" ON storage.objects;
DROP POLICY IF EXISTS "Allow public to read animal images" ON storage.objects;
DROP POLICY IF EXISTS "Allow users to delete their own uploads" ON storage.objects;

-- Policy 1: Allow authenticated users to upload to animal-images bucket
CREATE POLICY "Allow authenticated users to upload animal images"
ON storage.objects 
FOR INSERT 
WITH CHECK (
  bucket_id = 'animal-images' 
  AND auth.role() = 'authenticated'
);

-- Policy 2: Allow anyone to read animal images (public access)
CREATE POLICY "Allow public to read animal images"
ON storage.objects 
FOR SELECT 
USING (bucket_id = 'animal-images');

-- Policy 3: Allow users to delete their own uploads
CREATE POLICY "Allow users to delete their own uploads"
ON storage.objects 
FOR DELETE 
USING (
  bucket_id = 'animal-images' 
  AND auth.uid() = owner
);

-- Also enable RLS on storage.buckets
ALTER TABLE storage.buckets ENABLE ROW LEVEL SECURITY;

-- Drop existing bucket policies if they exist
DROP POLICY IF EXISTS "Allow public access to animal-images bucket" ON storage.buckets;

-- Allow public to list the bucket
CREATE POLICY "Allow public access to animal-images bucket"
ON storage.buckets 
FOR SELECT 
USING (name = 'animal-images');
