pipeline {
    agent any

    environment {
        VENV_DIR = ".venv"
        IMAGE_NAME = "matthewdocker26/commit-watch"
        WEBEX_BOT_TOKEN = credentials('webex-bot-token')
<<<<<<< Updated upstream
        DOCKERHUB_CREDS = credentials('DOCKERHUB_CREDS')
=======
        // WEBEX_ROOM_ID   = credentials('')
        
        // API keys from Jenkins credentials
        ABUSEIPDB_API_KEY = credentials('abuseipdb-api-key')
        VIRUSTOTAL_API_KEY = credentials('virustotal-api-key')
        
>>>>>>> Stashed changes
    }

    stages {
        stage('Checkout and Information') {
            steps {
                checkout scm
                sh '''
<<<<<<< Updated upstream
                    echo "Branch: ${BRANCH_NAME}"
                    echo "Change Target: ${CHANGE_TARGET}"
                    echo "Commit: $(git rev-parse --short HEAD)"
                    echo "Author: $(git log -1 --pretty=format:'%an')"
=======
                    python3 -m venv .venv
                    . .venv/bin/activate
                    pip install --upgrade pip
                    pip install -r app/requirements.txt
>>>>>>> Stashed changes
                '''
            }
        }

        stage('Virtual Environment Setup') {
            steps {
                sh '''
<<<<<<< Updated upstream
                    python3 -m venv ${VENV_DIR}
                    ${VENV_DIR}/bin/pip install --upgrade pip
                    ${VENV_DIR}/bin/pip install -r requirements.txt
                '''
            }
        }

        stage('Security and Vulnerability Checks') {
            steps {
                sh '''
                    ${VENV_DIR}/bin/pip install bandit
                    ${VENV_DIR}/bin/bandit -r . -x ./${VENV_DIR},./tests
                '''
            }
        }

        stage('Unit and Integration Tests') {
            steps {
                sh '''
                    ${VENV_DIR}/bin/pip install pytest
                    ${VENV_DIR}/bin/pytest
                '''
            }
        }

        stage('Docker Image Release') {
            when {
                allOf {
                    changeRequest()
                    expression { env.CHANGE_TARGET == 'main' }
                }
            }
            steps {
                sh '''
                    echo "${DOCKERHUB_CREDS_PSW}" | docker login -u "${DOCKERHUB_CREDS_USR}" --password-stdin
                    docker build -t ${IMAGE_NAME}:latest -t ${IMAGE_NAME}:${BUILD_NUMBER} .
                    docker push ${IMAGE_NAME}:latest
                    docker push ${IMAGE_NAME}:${BUILD_NUMBER}
                    docker logout
=======
                    . .venv/bin/activate
                    python3 -m pytest tests/ -v
>>>>>>> Stashed changes
                '''
            }
        }
    }

    post {
        always {
            script {
                def buildStatus = currentBuild.currentResult ?: 'SUCCESS'
                echo "Pipeline finished with status: ${buildStatus} (Webex notification script pending teammate)"
            }
        }
    }
}