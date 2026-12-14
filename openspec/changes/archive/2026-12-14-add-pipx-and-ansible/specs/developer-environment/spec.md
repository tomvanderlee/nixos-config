## ADDED Requirements

### Requirement: The pipx command is provisioned
The shared home-manager profile SHALL provide the `pipx` command on `PATH`, identically on every platform where the profile is activated, for installing command-line tools distributed on PyPI (such as the ttun client). The profile SHALL NOT install any such tool itself.

#### Scenario: pipx is available after activation
- **WHEN** the shared home profile is activated on a supported platform
- **THEN** `pipx --version` runs successfully without any additional installation step

#### Scenario: No PyPI tool is installed by the profile
- **WHEN** the shared home profile is activated on a host where `pipx` has not been used
- **THEN** `pipx list` reports no installed applications

### Requirement: The Ansible command-line tools are provisioned
The shared home-manager profile SHALL provide the `ansible` and `ansible-playbook` commands on `PATH`, identically on every platform where the profile is activated. The profile SHALL NOT create or manage any Ansible configuration, inventory or credentials.

#### Scenario: Ansible is available after activation
- **WHEN** the shared home profile is activated on a supported platform
- **THEN** `ansible --version` and `command -v ansible-playbook` succeed without any additional installation step

#### Scenario: No Ansible configuration is managed
- **WHEN** the shared home profile is activated on a host with no Ansible configuration of its own
- **THEN** no `ansible.cfg`, inventory or credential file is created by the profile
