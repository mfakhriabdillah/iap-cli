# IAP CLI - A Helper for Google Cloud IAP Connections

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

A simple, interactive command-line tool to manage SSH and Port Forwarding connections to Google Cloud VMs through Identity-Aware Proxy (IAP).

This script is designed for developers who need a quick and easy way to connect to GCP resources without manually constructing `gcloud` commands, especially when working across multiple projects.

This documentation also available in [Bahasa Indonesia](./README-Bahasa.md)



---
## 🚀 Features

-   **Interactive Menu**: A user-friendly menu to choose your action (SSH or Port Forward).
-   **Prerequisite Checks**: Automatically verifies that `gcloud` is installed and you are authenticated.
-   **Interactive Project & VM Selection**: Interactively lists and lets you select your target project and VM.
-   **Smart Auto-Selection**: If only one project or VM is found, it's selected automatically to speed up the workflow.
-   **Secure Port Forwarding**: Easily set up a secure tunnel to a port on your VM (e.g., for database access) without exposing it to the internet.
-   **Automatic Local Port**: For port forwarding, the script automatically finds an available local port on your machine.

---
## ✅ Prerequisites

Before you begin, ensure you have the following installed and configured:

1.  **Bash**: The script is designed for Linux, macOS, or Windows Subsystem for Linux (WSL).
2.  **Google Cloud SDK**: The `gcloud` command-line tool must be installed and available in your system's `PATH`.
3.  **Python 3**: Required for the automatic local port selection feature. This is pre-installed on most modern systems.
4.  **IAM Permissions**: The user or service account authenticated with `gcloud` needs the following roles in your GCP project(s):
    -   `Compute Viewer` (or a role with `compute.instances.list` and `compute.projects.get` permissions).
    -   `IAP-secured Tunnel User`.

---
## 💾 Installation

1.  **Download the script**
    Clone the repository to your local machine.
    ```bash
    git clone [https://github.com/mfakhriabdillah/iap-cli.git](https://github.com/mfakhriabdillah/iap-cli.git)
    cd iap-cli
    ```

2.  **Make it executable**
    Give the script execution permissions.
    ```bash
    chmod +x iap-cli.sh
    ```

3.  **(Recommended) Add to your PATH**
    For easy access from any directory, move the script to a location in your system's `PATH` and rename it.
    ```bash
    sudo mv iap-cli.sh /usr/local/bin/iap-cli
    ```

---
## 💡 Usage

Once installed, simply run the command from your terminal:

```bash
iap-cli
```

The script will then guide you through the following steps:
1.  **Choose an action**: Select whether you want to "Connect to VM via SSH" or "Forward Port".
2.  **Select a Project**: A list of available projects will be displayed. Choose one.
3.  **Select a VM**: A list of VMs within the chosen project will be displayed. Choose one.
4.  **Connect**:
    -   If you chose **SSH**, a secure shell session will start immediately.
    -   If you chose **Port Forward**, you will be prompted to enter the remote port on the VM (e.g., `3306`). The script will then start the tunnel and display the local port it has opened for you.

To stop the port forwarding tunnel, simply return to the terminal window where it's running and press `Ctrl + C`.

---
## 📜 License

This project is licensed under the MIT License - see the [LICENSE](https://github.com/mfakhriabdillah/iap-cli/blob/main/LICENSE) file for details.
