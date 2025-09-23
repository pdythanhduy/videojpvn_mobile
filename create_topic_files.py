#!/usr/bin/env python3
"""
Script to create missing topic files based on index.json
"""

import json
import os
from pathlib import Path

def create_topic_file(topic_id, name, level, icon):
    """Create a topic file with the given parameters"""
    
    # Create the topic data structure
    topic_data = {
        "id": topic_id,
        "name": name,
        "level": level,
        "icon": icon,
        "words": [],
        "sentences": []
    }
    
    # Create the file path
    file_path = f"assets/data/topics/{topic_id}.json"
    
    # Write the file
    with open(file_path, 'w', encoding='utf-8') as f:
        json.dump(topic_data, f, ensure_ascii=False, indent=2)
    
    print(f"Created: {file_path}")

def main():
    """Main function to create all missing topic files"""
    
    # Read the index.json file
    with open('assets/data/topics/index.json', 'r', encoding='utf-8') as f:
        data = json.load(f)
    
    topics = data['topics']
    
    # Create the topics directory if it doesn't exist
    os.makedirs('assets/data/topics', exist_ok=True)
    
    # Process each topic
    for topic in topics:
        topic_id = topic['id']
        name = topic['name']
        level = topic['level']
        icon = topic['icon']
        
        # Check if the file already exists
        file_path = f"assets/data/topics/{topic_id}.json"
        if not os.path.exists(file_path):
            create_topic_file(topic_id, name, level, icon)
        else:
            print(f"Already exists: {file_path}")
    
    print(f"\nProcessed {len(topics)} topics")

if __name__ == "__main__":
    main()
