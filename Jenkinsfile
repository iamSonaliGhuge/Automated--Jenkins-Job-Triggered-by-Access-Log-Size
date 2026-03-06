pipeline {
    agent any

    parameters {
        string(name: 'LOG_PATH', defaultValue: '/var/log/httpd/access_log')
    }

    stages {

        stage('Upload Log to S3') {
            steps {
                sh '''
                aws s3 cp $LOG_PATH s3://sonali-log-bucket-terraform/
                '''
            }
        }

        stage('Verify Upload') {
            steps {
                sh '''
                aws s3 ls s3://sonali-log-bucket-terraform/
                '''
            }
        }

        stage('Clear Log File') {
            steps {
                sh '''
                sudo truncate -s 0 $LOG_PATH
                '''
            }
        }

    }
}