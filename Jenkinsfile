pipeline {
    agent any

    environment {
        APP_NAME = 'commit-watch'

        // Bot token pulled from Jenkins global credentials
        WEBEX_BOT_TOKEN = credentials('webex-bot-token')
        // WEBEX_ROOM_ID   = credentials('')
    }

    stages {

        // Print basic build context so commits and branches are easy to trace in console logs
        stage('Checkout & Info') {
            steps {
                echo "Starting CI/CD build for ${APP_NAME}"
                echo "Branch: ${env.GIT_BRANCH ?: 'main'} | Commit: ${env.GIT_COMMIT ?: 'unknown'}"
            }
        }

        // Set up an isolated Python virtual environment and install project dependencies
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

        // Run the unit tests inside the virtual environment
        stage('Run Unit Tests') {
            steps {
                sh '''
                    . .venv/bin/activate
                    python3 -m unittest discover -s tests -v
                '''
            }
        }
    }

    // Temporary post-build placeholders
    post {
        success {
            echo "[PLACEHOLDER] Build succeeded for ${APP_NAME} (#${env.BUILD_NUMBER}). Webex notification pending."
        }
        failure {
            echo "[PLACEHOLDER] Build failed for ${APP_NAME} (#${env.BUILD_NUMBER}). Webex notification pending."
        }
    }
}