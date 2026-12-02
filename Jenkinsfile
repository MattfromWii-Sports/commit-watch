pipeline {
    agent any

    environment {
        APP_NAME = 'commit-watch'
    }

    stages {
        stage('Checkout & Info') {
            steps {
                echo "Starting CI/CD build for ${APP_NAME}"
                echo "Branch: ${env.GIT_BRANCH ?: 'main'} | Commit: ${env.GIT_COMMIT ?: 'unknown'}"
            }
        }

        stage('Install Dependencies') {
            steps {
                sh '''
                    python3 -m venv .venv
                    . .venv/bin/activate
                    pip install --upgrade pip
                    pip install -r requirements.txt
                '''
            }
        }

        stage('Run Unit Tests') {
            steps {
                sh '''
                    . .venv/bin/activate
                    python3 -m unittest discover -s tests -v
                '''
            }
        }
    }

    post {
        success {
            echo 'Unit tests PASSED. Ready to send Webex success alert.'
        }
        failure {
            echo 'Build or unit tests FAILED. Ready to send Webex failure alert.'
        }
    }
}