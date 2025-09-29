#!/bin/bash

# ====================================================================================
# IAP-CLI : A custom IAP Connection for Linux User
#
# Description:
# An interactive script to connect to Google Cloud VMs. It provides options for
# a direct SSH session or Port Forwarding for other applications (e.g., a Database Client, File uploader).
#
# ====================================================================================

# --- Helper Variables and Functions ---
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Function to exit with an error message
function die() {
    echo -e "\n${RED}❌ Error: $1${NC}\n"
    exit 1
}

# Function to select a project
function select_project() {
    echo "⚙️  Step 3/5: Fetching project list..."
    local PROJECT_LIST
    PROJECT_LIST=$(gcloud projects list --format="value(projectId, name)" --sort-by=name 2>/dev/null)
    if [ -z "$PROJECT_LIST" ]; then
        die "No projects found, or you don't have permission to list them."
    fi

    local NUM_PROJECTS
    NUM_PROJECTS=$(echo "$PROJECT_LIST" | wc -l)

    if [ "$NUM_PROJECTS" -eq 1 ]; then
        PROJECT_ID=$(echo "$PROJECT_LIST" | awk '{print $1}')
        local PROJECT_NAME
        PROJECT_NAME=$(echo "$PROJECT_LIST" | awk '{id=$1; $1=""; print substr($0,2)}')
        echo -e "${GREEN}Only 1 project found, auto-selecting:${YELLOW} $PROJECT_NAME ($PROJECT_ID)${NC}\n"
    else
        echo -e "${YELLOW}Please select the destination project:${NC}"
        PS3="Select a project number: "
        local options=()
        while IFS= read -r line; do
            options+=("$(awk '{id=$1; $1=""; name=substr($0,2); print name " (" id ")"}' <<< "$line")")
        done <<< "$PROJECT_LIST"

        select opt in "${options[@]}"; do
            if [[ -n "$opt" ]]; then
                PROJECT_ID=$(echo "$PROJECT_LIST" | sed -n "${REPLY}p" | awk '{print $1}')
                echo -e "\n${GREEN}Project selected:${YELLOW} $PROJECT_ID${NC}\n"
                break
            else
                echo "Invalid selection. Please try again."
            fi
        done
    fi
}

# Function to select a VM
function select_vm() {
    echo "⚙️  Step 4/5: Fetching VM list in project '$PROJECT_ID'..."
    local INSTANCE_LIST
    INSTANCE_LIST=$(gcloud compute instances list --project="$PROJECT_ID" --format="value(name,zone.basename())" --sort-by=name 2>/dev/null)
    if [ -z "$INSTANCE_LIST" ]; then
        die "No VMs found in project '$PROJECT_ID'."
    fi

    local NUM_INSTANCES
    NUM_INSTANCES=$(echo "$INSTANCE_LIST" | wc -l)

    if [ "$NUM_INSTANCES" -eq 1 ]; then
        SELECTED_INSTANCE="$INSTANCE_LIST"
        INSTANCE_NAME=$(echo "$SELECTED_INSTANCE" | awk '{print $1}')
        echo -e "${GREEN}Only 1 VM found, auto-selecting:${YELLOW} $INSTANCE_NAME${NC}\n"
    else
        echo -e "${YELLOW}Please select the destination VM:${NC}"
        PS3="Select a VM number: "
        local options=()
        while IFS= read -r line; do
            options+=("$(awk '{print $1 " (zone: "$2")"}' <<< "$line")")
        done <<< "$INSTANCE_LIST"

        select opt in "${options[@]}"; do
            if [[ -n "$opt" ]]; then
                SELECTED_INSTANCE=$(echo "$INSTANCE_LIST" | sed -n "${REPLY}p")
                break
            else
                echo "Invalid selection. Please try again."
            fi
        done
    fi
    # Extract the name and zone from the selected VM
    read -r INSTANCE_NAME ZONE <<< "$SELECTED_INSTANCE"
}

function connect_ssh() {
    echo -e "\n--- Mode: Connect to VM via SSH ---\n"
    select_project
    select_vm

    echo ""
    echo -e "${GREEN}✅ Ready to connect...${NC}"
    echo "----------------------------------"
    echo -e "  Project  : ${YELLOW}$PROJECT_ID${NC}"
    echo -e "  VM       : ${YELLOW}$INSTANCE_NAME${NC}"
    echo -e "  Zone     : ${YELLOW}$ZONE${NC}"
    echo "----------------------------------"
    echo "Starting SSH session explicitly via IAP Tunnel..."

    gcloud compute ssh "$INSTANCE_NAME" \
        --project="$PROJECT_ID" \
        --zone="$ZONE" \
        --tunnel-through-iap

    echo "SSH session closed."
}

function forward_port() {
    echo -e "\n--- Mode: Forward Port to Application ---\n"
    select_project
    select_vm

    echo "⚙️  Step 5/5: Configuring Port Forwarding..."
    local REMOTE_PORT
    local LOCAL_PORT

    # Ask for the remote port on the VM
    while true; do
        read -p "Enter the port on the destination VM (e.g., 3306 for MySQL): " REMOTE_PORT
        [[ $REMOTE_PORT =~ ^[0-9]+$ ]] && break || echo -e "${RED}Input must be a number.${NC}"
    done

    # --- CHANGE ---
    # Find a free local port automatically using Python.
    echo "🔎 Finding a free local port automatically..."
    LOCAL_PORT=$(python3 -c 'import socket; s=socket.socket(); s.bind(("", 0)); print(s.getsockname()[1]); s.close()')

    if [ -z "$LOCAL_PORT" ]; then
        die "Failed to find a local port automatically. Please ensure Python 3 is installed."
    fi
    echo -e "${GREEN}Local port auto-selected:${YELLOW} $LOCAL_PORT${NC}"
    # --- END CHANGE ---

    echo ""
    echo -e "${GREEN}✅ Ready to start IAP Tunnel...${NC}"
    echo "----------------------------------------------------"
    echo -e "  Project      : ${YELLOW}$PROJECT_ID${NC}"
    echo -e "  VM           : ${YELLOW}$INSTANCE_NAME${NC} (on port ${YELLOW}$REMOTE_PORT${NC})"
    echo -e "  Available at : ${YELLOW}localhost:$LOCAL_PORT${NC} (on your computer)"
    echo "----------------------------------------------------"
    echo "Starting IAP Tunnel. Leave this terminal running."
    echo -e "${YELLOW}Press Ctrl+C to close the tunnel when you are finished.${NC}"

    gcloud compute start-iap-tunnel "$INSTANCE_NAME" "$REMOTE_PORT" \
        --local-host-port="localhost:$LOCAL_PORT" \
        --project="$PROJECT_ID" \
        --zone="$ZONE"
}


# --- MAIN SCRIPT ---

# Initial validation
echo "⚙️  Step 1/5: Checking for gcloud installation..."
if ! command -v gcloud &> /dev/null; then
    die "'gcloud' command not found. Please install the Google Cloud SDK first."
fi
echo -e "${GREEN}✅ gcloud is installed.${NC}\n"

echo "⚙️  Step 2/5: Checking authentication status..."
ACTIVE_ACCOUNT=$(gcloud auth list --filter=status:ACTIVE --format="value(account)" 2>/dev/null)
if [ -z "$ACTIVE_ACCOUNT" ]; then
    die "You are not logged into gcloud. Please run 'gcloud auth login' first."
fi
echo -e "${GREEN}✅ Logged in as:${YELLOW} $ACTIVE_ACCOUNT${NC}\n"

# Main Menu
echo -e "${YELLOW}What would you like to do?${NC}"
PS3="Select an action number: "
select mode in "Connect to VM via SSH" "Forward Port to another application"; do
    case $mode in
        "Connect to VM via SSH")
            connect_ssh
            break
            ;;
        "Forward Port to another application")
            forward_port
            break
            ;;
        *)
            echo "Invalid selection."
            ;;
    esac
done