# 🚀 Infrastructure Provisioning Guide

This guide outlines the standard workflow for provisioning and managing resources in this repository. Follow these steps to ensure secure, consistent, and error-free deployments.

---

## 🏗️ 1. Where to Start: The Big Picture

We use a **"Local-Driven Architecture"**. Instead of putting every single detail in `.tfvars`, we use logic files like `virtual-machines.tf`, `nsg.tf`, and `subnet.tf` to manage configurations.

### **The workflow sequence:**
1.  **Network first**: Ensure you have a subnet and it's registered in `subnets_lookup`.
2.  **Toggle on**: Enable the service in `terraform.tfvars`.
3.  **Define Config**: Add the resource details (VMs in `virtual-machines.tf`, etc.).
4.  **Security**: Define NSG rules and Private Endpoints.

---

## 🛡️ 2. Best Practices & Avoiding Dependency Cycles

One of the most common Terraform issues is a **Circular Dependency**. This happens when Resource A depends on B, and B depends on A.

### **The Golden Rule for NSGs:**
*   **DO NOT** link a VM to an NSG inside the VM module.
*   **DO** use the `nsg.tf` file to manage the association. 
*   In `nsg.tf`, we use the `nic_ids` map to "pull" the NIC ID from the VM module *after* it's created. This keeps the dependency flow one-way: `Subnet -> VM -> NSG`.

### **Handling Resource Deletion:**
*   **Public IP Detach**: If you want to delete a Public IP assigned to a VM, first update the VM to set its `public_ip_id` to `null`, then delete the IP resource. Otherwise, Azure will throw a "Public IP in use" error.

---

## 🐧 3. Managing Virtual Machines (Unified)

Use the dedicated `virtual-machines.tf` file.
*   **Unification**: Use the `vm` module for both Linux and Windows. Set `os_type` to differentiate.
*   **Automatic Pip Link**: If you name a Public IP in `public-ip.tf` with the same key as your VM (e.g., `"jumpbox"`), the system will automatically link them.
*   **Safety**: Changing the `name`, `resource_group`, or `os_type` of a VM will **destroy and recreate** it. Always back up data!

---

## 🔒 4. API Management (APIM) Warnings

*   **Internal Mode**: We deploy APIM in `Internal` mode. This means the management plane is only accessible via the VNet.
*   **Network Change = Destruction**: Changing any network setting (Internal/External/None) or the subnet will trigger a **replacement**. You will lose manually created APIs and subscriptions.
*   **Soft Delete**: If APIM destruction fails with a "Purge Forbidden" error, it's normal. We've configured the provider to skip the purge to avoid permission issues. You may have to wait 48 hours to reuse the same name.

---

## 🛠️ 5. Deployment Commands

### **Step 1: Validation**
Always run validation before applying:
```powershell
terraform validate
```

### **Step 2: Syncing Environments**
After making changes in `dev/`, use the sync script to update `stg/` and `prod/` instantly:
```powershell
# From the scripts directory
.\sync_environments.ps1
```

### **Step 3: Apply**
```powershell
terraform plan -out=main.tfplan
terraform apply main.tfplan
```

---

## ✅ 6. Provisioning Checklist
1. [ ] **Subnet**: Does it exist in `subnet.tf` locals?
2. [ ] **Toggle**: Is the service turned `true` in `terraform.tfvars`?
3. [ ] **Naming**: Does it follow the [Naming Guide](../more-info/naming.md)?
4. [ ] **NSG**: Is the new resource accounted for in `nsg.tf`?
5. [ ] **Endpoint**: Is a Private Endpoint defined in `pep.tf`?
