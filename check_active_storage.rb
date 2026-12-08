#!/usr/bin/env ruby
# Script to check ActiveStorage blob keys against actual files on disk

require 'bundler/setup'
require 'active_record'
require 'active_storage/engine'

# Load Rails environment
require_relative 'config/environment'

puts "Checking ActiveStorage blobs vs disk files..."
puts "=" * 60

blobs = ActiveStorage::Blob.all

blobs.each do |blob|
  key = blob.key
  filename = blob.filename
  id = blob.id
  
  # ActiveStorage Disk service path: storage/XX/YY/ZZZZ...
  # where key is XXYYZZZZ...
  expected_path = Rails.root.join("storage", key[0..1], key[2..3], key)
  
  exists = File.exist?(expected_path)
  status = exists ? "✓ EXISTS" : "✗ MISSING"
  
  puts "#{status} | ID: #{id} | Key: #{key} | Filename: #{filename}"
  puts "         Path: #{expected_path}"
  
  unless exists
    # Try to find if file exists elsewhere
    possible_matches = Dir.glob(Rails.root.join("storage", "**", "*")).select do |f|
      File.file?(f) && File.basename(f) == key
    end
    
    if possible_matches.any?
      puts "         Found at: #{possible_matches.join(', ')}"
    end
  end
  
  puts
end

puts "=" * 60
puts "Total blobs: #{blobs.count}"
missing = blobs.count { |b| !File.exist?(Rails.root.join("storage", b.key[0..1], b.key[2..3], b.key)) }
puts "Missing files: #{missing}"
