#!/bin/bash

# Script to create Angular component with module and auto-routing (Angular 18.2.20)
# Usage: ./create-component.sh <component-name> [module-name] [route-path]

if [ -z "$1" ]; then
    echo "Usage: $0 <component-name> [module-name] [route-path]"
    echo "Example: $0 user-list users /users"
    echo "Example: $0 home app /home"
    exit 1
fi

COMPONENT_NAME=$1
MODULE_NAME=${2:-app}
ROUTE_PATH=${3:-"/$COMPONENT_NAME"}

echo "Creating component: $COMPONENT_NAME in module: $MODULE_NAME"
echo "Route path will be: $ROUTE_PATH"

# If module doesn't exist and it's not 'app', create it
if [ "$MODULE_NAME" != "app" ] && [ ! -d "src/app/$MODULE_NAME" ]; then
    echo "Creating module: $MODULE_NAME"
    ng generate module $MODULE_NAME --routing=true
fi

# Generate component without standalone flag
if [ "$MODULE_NAME" = "app" ]; then
    ng generate component $COMPONENT_NAME --module=app --standalone=false
    COMPONENT_PATH="$COMPONENT_NAME"
else
    ng generate component $MODULE_NAME/$COMPONENT_NAME --module=$MODULE_NAME
    COMPONENT_PATH="$MODULE_NAME/$COMPONENT_NAME"
fi

# Convert component name to PascalCase for import
COMPONENT_CLASS_NAME=$(echo "$COMPONENT_NAME" | sed -r 's/(^|-)([a-z])/\U\2/g' 2>/dev/null || echo "$COMPONENT_NAME" | perl -pe 's/(^|-)([a-z])/\U$2/g')Component

# Add route to app-routing.module.ts
ROUTING_FILE="src/app/app-routing.module.ts"

if [ -f "$ROUTING_FILE" ]; then
    echo "Adding route to $ROUTING_FILE"
    
    # Create import line
    IMPORT_LINE="import { ${COMPONENT_CLASS_NAME} } from './${COMPONENT_PATH}/${COMPONENT_NAME}.component';"
    
    # Check if import already exists
    if ! grep -q "${COMPONENT_CLASS_NAME}" "$ROUTING_FILE"; then
        # Find the line number of the last import
        LAST_IMPORT_LINE=$(grep -n "^import" "$ROUTING_FILE" | tail -1 | cut -d: -f1)
        
        if [ -n "$LAST_IMPORT_LINE" ]; then
            # Add import after the last import line
            sed -i.bak "${LAST_IMPORT_LINE}a\\
${IMPORT_LINE}" "$ROUTING_FILE"
        fi
    fi
    
    # Add route to routes array
    # Find the line with "const routes: Routes = ["
    ROUTES_LINE=$(grep -n "const routes: Routes = \[" "$ROUTING_FILE" | cut -d: -f1)
    
    if [ -n "$ROUTES_LINE" ]; then
        # Calculate the line number where to insert (right after the [ )
        INSERT_LINE=$((ROUTES_LINE + 1))
        
        # Check if route already exists
        if ! grep -q "path: '${ROUTE_PATH#/}'" "$ROUTING_FILE"; then
            # Insert the route
            sed -i.bak "${INSERT_LINE}i\\
  { path: '${ROUTE_PATH#/}', component: ${COMPONENT_CLASS_NAME} }," "$ROUTING_FILE"
        fi
    fi
    
    # Clean up backup file
    rm -f "$ROUTING_FILE.bak"
    
    echo "✓ Route added successfully!"
    
    # Show the routing file for verification
    echo ""
    echo "Current routes:"
    grep -A 20 "const routes: Routes" "$ROUTING_FILE" | head -20
else
    echo "Warning: app-routing.module.ts not found. Please add route manually:"
    echo "  { path: '${ROUTE_PATH#/}', component: ${COMPONENT_CLASS_NAME} }"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✓ Component created successfully!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Component: $COMPONENT_NAME"
echo "Module: $MODULE_NAME"
echo "Route: $ROUTE_PATH"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Access it at: http://localhost:4200${ROUTE_PATH}"
echo ""
echo "Add navigation link to app.component.html:"
echo "<a routerLink=\"${ROUTE_PATH}\">Go to ${COMPONENT_NAME}</a>"
