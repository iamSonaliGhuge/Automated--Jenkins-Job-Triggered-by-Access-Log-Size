# Automated--Jenkins-Job-Triggered-by-Access-Log-Size


 ### Project Overview
This project demonstrates a fully automated system where a Jenkins job is triggered automatically when an Apache access log file exceeds **1GB** in size. Once triggered, the job:

    1. Uploads the log file to an **Amazon S3 bucket**.
    2. Clears the original log file after successful upload.
    3. Ensures the process runs automatically using **cron / systemd timer**.

This setup is implemented on **AWS EC2** using **Terraform**, **Jenkins**, **AWS CLI**, and **shell scripting**, demonstrating automation, monitoring, and cloud storage integration.

---

## Architecture

![](./img/aritecture.png)

**Flow Explanation:**

    - `monitor_log.sh` monitors `/var/log/httpd/access_log`.
    - If log size > 1GB, it triggers the Jenkins pipeline job.
    - Jenkins pipeline:
    - Uploads log to S3 bucket.
    - Verifies upload.
    - Clears original log file.
    - Systemd timer ensures this script runs every 5 minutes automatically.

![](./img/access%20keys.png)    

---

### Technologies Used

- **AWS Services**: EC2, S3, IAM  
 - **Infrastructure as Code**: Terraform  
- **CI/CD Tool**: Jenkins (Pipeline Job)  
- **Scripting**: Bash Shell  
- **Automation**: Systemd Timer / Cron  
- **AWS CLI**: For S3 interaction 

### S3 pipeline
![](./img/console%20output.png)
---

### Logs pipeline:
![](./img/console%20.png)

## Setup Instructions

### 1. AWS & Terraform

### 1. Create an S3 bucket using Terraform:

      ```bash
     terraform init
     terraform apply

### 2. Ensure your EC2 instance has AWS CLI configured:

     aws configure

- Enter Access Key ID, Secret Access Key, Region, and Output format.

### 2.Jenkins Setup

#### 1.Install Jenkins on EC2:

    sudo yum install java-17-amazon-corretto -y
    sudo wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
    sudo rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io.key
    sudo yum install jenkins -y
    sudo systemctl start jenkins
    sudo systemctl enable jenkins

 ![](./img/unlock%20jenkins%20.png)

### 2.Create a Pipeline Job with the following script:

pipeline {
    agent any

    environment {
        BUCKET = "YOUR-BUCKET-NAME"
        LOGFILE = "/var/log/httpd/access_log"
    }

    stages {
        stage('Upload Log to S3') {
            steps {
                sh 'sudo aws s3 cp $LOGFILE s3://$BUCKET/'
            }
        }

        stage('Verify Upload') {
            steps {
                sh 'aws s3 ls s3://$BUCKET/'
            }
        }

        stage('Clear Log File') {
            steps {
                sh 'sudo truncate -s 0 $LOGFILE'
            }
        }
    }
}

![](./img/s3%20bucket.png)

### 3.Log Monitoring Script:

    Create /home/ec2-user/monitor_log.sh:
    #!/bin/bash

    LOGFILE="/var/log/httpd/access_log"
    SIZE=$(sudo du -m "$LOGFILE" | cut -f1)

    if [ "$SIZE" -ge 1024 ]; then
    echo "Log file exceeded 1GB"
    curl -X POST http://localhost:8080/job/log-upload-job/buildWithParameters?LOG_PATH=$LOGFILE
else
    echo "Log size normal"
fi

    Make it executable:

    chmod +x /home/ec2-user/monitor_log.sh

![](./img/logs.png)

### 4. Automate Script Execution

     Using systemd timer (recommended for EC2):

     Service: /etc/systemd/system/log-monitor.service

     [Unit]
     Description=Monitor Apache Access Log Size

     [Service]
     Type=simple
     ExecStart=/home/ec2-user/monitor_log.sh  

     [Unit]
     Description=Run log monitor every 5 minutes

     [Timer]
     OnBootSec=5min
     OnUnitActiveSec=5min
     Unit=log-monitor.service

    [Install]
    WantedBy=timers.target   

### Start the timer:

     sudo systemctl daemon-reload
     sudo systemctl enable log-monitor.timer
     sudo systemctl start log-monitor.timer

### 5. Testing

#### 1.Artificially increase log size:

sudo dd if=/dev/zero of=/var/log/httpd/access_log bs=1M count=1200

#### 2.Run monitoring script:

/home/ec2-user/monitor_log.sh

#### 3.Verify S3 bucket:

aws s3 ls s3://YOUR-BUCKET-NAME

#### 4.Check cleared log:
ls -lh /var/log/httpd/access_log

### Author
Sonali Ghuge

DevOps & Cloud Enthusiast

Email sonalighuge98@gmail.com

GitHub https://github.com/iamSonaliGhuge

LinkedIn https://www.linkedin.com/in/sonali-ghuge-b6635131b


