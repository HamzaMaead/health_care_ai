import os
import re

models_dir = r"lib\features\models"
for file in os.listdir(models_dir):
    if not file.endswith("_model.dart"):
        continue
    filepath = os.path.join(models_dir, file)
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Fix map.timestamp -> map['date'] or map['timestamp']? 
    # Let's replace map.timestamp.toString().substring(0, 16) with map['date']
    # And map.type with map['type']
    
    # Actually just replace map.timestamp with map['timestamp'] and map.type with map['type']
    content = content.replace('map.timestamp', "map['timestamp']")
    content = content.replace('map.type', "map['type']")
    content = content.replace('map.date', "map['date']")
    
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)

print("Fixed models.")
