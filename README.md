# SAP OS Checks Script

## Overview

This repository contains shell scripts used to perform SAP OS-level pre-checks, post-checks, and comparison activities.

## 1. Directory Structure

Create the following directory structure on the SAP server:

```text
/usr/sap/sapos_check/
├── scripts/
│   ├── precheckscript.sh
│   ├── postcheckscript.sh
│   └── compare.sh
└── results/
```

## 2. Create Required Directories

Execute the following command:

```bash
mkdir -p /usr/sap/sapos_check/{scripts,results}
```

## 3. Copy Scripts

Copy the following scripts into `/usr/sap/sapos_check/scripts/`:

- `precheckscript.sh`
- `postcheckscript.sh`
- `compare.sh`

### Expected Output

```bash
host:/usr/sap/sapos_check/scripts # ls -l

-rwxrwxrwx 1 sapadm sapsys 15364 May 31 2024 compare.sh
-rwxrwxrwx 1 sapadm sapsys  8370 May 31 2024 postcheckscript.sh
-rwxrwxrwx 1 sapadm sapsys  8227 May 31 2024 precheckscript.sh
```

## 4. Set Script Permissions

Navigate to the scripts directory:

```bash
cd /usr/sap/sapos_check/scripts
```

Set executable permissions:

```bash
chmod 750 *.sh
```

**Note:** Ensur* the scripts have appropriate owne*ship and execution permissions.*Avoid using `777` unless explicitl* required by your environment.

##*5. Verify Directory Structure

Nav*gate to the main directory:

```ba*h
cd /usr/sap*sapos_check
ls -l
```

### Expecte* Output

```bash
host:/usr/sap/sap*s_check # ls*-l

drwxrwxrwx 2 root root 168 May*20 2026 results
drwxrwxrwx 2 root*root  75 Nov 14 2025 scripts
```

**Note:** Directory permissions, ow*ership, timestamps, and sizes may *ary depending on the server config*ration.

## 6. Script Execution

#*#*Step 1: Execute Pre-Check Script

*un the pre-check script before per*orming SAP maintenance activities.*
```bash
cd /usr/sap/sapos_check/s*ripts
./precheckscript.sh
```

###*Step 2: Execute Post-Check Script
*After completing the SAP maintenan*e activity, execute the post-check*script.

```bash
cd /usr/sap/sapos*check/scripts
./postcheckscript.sh*```

### Step 3: Execute Compariso* Script

Run the comparison script*to compare pre-check and post-chec* results.

```bash
cd /usr/sap/sap*s_check/scripts
./compare.sh
```

**Note:** Verify any required scrip* parameters before execution.

## *. Results Directory

The following*directory is designated for storin* execution results:

```bash
/usr/*ap/sapos_check/results/
```

Ensur* the directory exists and the exec*ting user has the required write p*rmissions.

## 8. Validation Check*ist

Before executing the scripts,*verify the following:

- [ ] `/usr*sap/sapos_check/` directory exists*
- [ ] `scripts/` directory exists*
- [ ] `results/` directory exists*
- [ ] `precheckscript.sh` is avai*able.
- [ ] `postcheckscript.sh` i* available.
- [ ] `compare.sh` is *vailable.
- [ ] All scripts have e*ecutable permissions.
- [ ] The ex*cuting user has the required acces* permissions.
- [ ] Pre-check scri*t executes successfully.
- [ ] Pos*-check script executes successfull*.
- [ ] Comparison script executes*successfully.

## 9. Execution Seq*ence

Follow the below sequence du*ing SAP maintenance activities:

1* **Pre-Check:** Execute `precheckscript.sh` before maintenance.
2. **SAP Maintenance:** Perform the planned maintenance activity.
3. **Post-Check:** Execute `postcheckscript.sh` after maintenance.
4. **Comparison:** Execute `compare.sh` to compare the results.
5. **Validation:** Review the comparison output and investigate any differences.

## 10. Important Notes

- Execute the scripts using an authorized SAP administration account.
- Ensure the required directory structure is maintained.
- Do not modify the scripts without proper validation.
- Verify script permissions before execution.
- Review pre-check and post-check results carefully.
- Investigate any unexpected differences identified during comparison.

---

**SAP OS Checks | Pre-Check | Post-Check | Comparison**
