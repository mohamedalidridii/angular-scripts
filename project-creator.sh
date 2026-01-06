#!/bin/bash

# Script to create Angular 18.2.20 project with modules (no standalone)
# Usage: ./create-ng-project.sh <project-name>

if [ -z "$1" ]; then
    echo "Usage: $0 <project-name>"
    exit 1
fi

PROJECT_NAME=$1

echo "Creating Angular 18.2.20 project: $PROJECT_NAME"

# Create Angular project without standalone components
ng new $PROJECT_NAME --routing=true --style=css --standalone=false --skip-git=false --package-manager=npm

cd $PROJECT_NAME

# Create db.json for json-server
cat > db.json << 'EOF'
{
  "items": [],
  "categories": [
    {"id": 1, "name": "Category 1"},
    {"id": 2, "name": "Category 2"}
  ]
}
EOF

# Install json-server
npm install json-server --save-dev

# Add json-server script to package.json
npm pkg set scripts.json-server="json-server --watch db.json --port 3000"

echo "Project created successfully!"
echo "Compatible with Angular CLI 18.2.20"
echo "Run 'npm run json-server' to start the JSON server"
echo "Run 'ng serve' to start the Angular app"
