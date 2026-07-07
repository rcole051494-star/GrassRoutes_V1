import os
import subprocess
import glob

# Ensure output directories exist
output_dir = "docs/exported"
os.makedirs(output_dir, exist_ok=True)

# Find all markdown files in our legal and docs folders
doc_files = glob.glob("docs/*.md")
legal_files = glob.glob("web/src/app/legal/*.md")

all_files = doc_files + legal_files

for md_file in all_files:
    basename = os.path.basename(md_file).replace(".md", "")
    docx_path = os.path.join(output_dir, f"{basename}.docx")
    
    print(f"Processing {md_file}...")
    # Generate DOCX
    try:
        subprocess.run(["C:\\Users\\reaga\\AppData\\Local\\Pandoc\\pandoc.exe", md_file, "-o", docx_path], check=True)
        print(f"  - Created {docx_path}")
    except Exception as e:
        print(f"  - Error creating DOCX for {md_file}: {e}")

print("\nDone! Exported Word documents are in docs/exported/")
