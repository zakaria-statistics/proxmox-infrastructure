# Gemini Interaction Rules

## Command Execution Priority
- **User Priority:** The user always has the first priority to execute shell commands, Ansible playbooks, or Terraform actions manually.
- **Agent Action:** The agent should provide the necessary commands and instructions but should not execute them autonomously unless explicitly requested by the user for a specific task.
