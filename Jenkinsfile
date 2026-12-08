pipeline {
    agent any

    environment {
        VENV_DIR = ".venv"
        IMAGE_NAME = "matthewdocker26/commit-watch"
        WEBEX_BOT_TOKEN = credentials('webex-bot-token')
        DOCKERHUB_CREDS = credentials('DOCKERHUB_CREDS')
    }

    stages {
        stage('Checkout and Information') {
            steps {
                checkout scm
                sh '''
                    echo "Branch: ${BRANCH_NAME}"
                    echo "Change Target: ${CHANGE_TARGET}"
                    echo "Commit: $(git rev-parse --short HEAD)"
                    echo "Author: $(git log -1 --pretty=format:'%an')"
                '''
            }
        }

        stage('Virtual Environment Setup') {
            steps {
                sh '''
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
                    branch 'main'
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
                '''
            }
        }
    }

    post {
        always {
            script {
                def buildStatus = currentBuild.currentResult ?: 'SUCCESS'
                sh """
                    ${VENV_DIR}/bin/python scripts/notify_webex.py "${buildStatus}"
                """
            }
        }
    }
}