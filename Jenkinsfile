pipeline {
    agent any

    environment {
        VENV_DIR = ".venv"
        IMAGE_NAME = "matthewdocker26/commit-watch"
        WEBEX_BOT_TOKEN = credentials('MmI3NTFlMmYtM2Y5OS00ZGUzLWJkNGQtZTgyMTlmNDUzNGZhYTk0MTY3M2YtMWM2_PS65_8ff5927a-d061-410c-b007-22c452dfde0c')
        DOCKERHUB_CREDS = credentials('DOCKERHUB_CREDS')
        WEBEX_ROOM_ID = credentials('Y2lzY29zcGFyazovL3VybjpURUFNOnVzLXdlc3QtMl9yL1JPT00vNDQ5MDg0YzAtZjJhYS0xMWYxLWJlMGUtYWRjZjQ0NTQzNzRi')
        
        // API keys from Jenkins credentials
        ABUSEIPDB_API_KEY = credentials('abuseipdb-api-key')
        VIRUSTOTAL_API_KEY = credentials('virustotal-api-key')
    }

    stages {
        stage('Checkout and Information') {
            steps {
                checkout scm
                sh '''
                    echo "Branch: ${BRANCH_NAME}"
                    echo "Change Target: ${CHANGE_TARGET}"
                    echo "Change ID: ${CHANGE_ID}"
                    echo "Commit: $(git rev-parse --short HEAD)"
                    echo "Author: $(git log -1 --pretty=format:'%an')"
                '''
            }
        }

        stage('Setup and Install Dependencies') {
            steps {
                sh '''
                    # Create virtual environment
                    python3 -m venv ${VENV_DIR}
                    . ${VENV_DIR}/bin/activate
                    
                    # Upgrade pip and install dependencies
                    pip install --upgrade pip
                    pip install -r app/requirements.txt
                    
                    # Create .env file from Jenkins credentials
                    cat > app/.env << 'ENVEOF'
ABUSEIPDB_API_KEY=${ABUSEIPDB_API_KEY}
VIRUSTOTAL_API_KEY=${VIRUSTOTAL_API_KEY}
ENVEOF
                '''
            }
        }

        stage('Security and Vulnerability Checks') {
            steps {
                sh '''
                    . ${VENV_DIR}/bin/activate
                    bandit -c .bandit -r . -x ./${VENV_DIR},./tests
                '''
            }
        }

        stage('Unit and Integration Tests') {
            steps {
                sh '''
                    . ${VENV_DIR}/bin/activate
                    pytest tests/ -v
                '''
            }
        }

        stage('Docker Image Release') {
            when {
                anyOf {
                    branch 'main'
                    allOf {
                        changeRequest()
                        expression { env.CHANGE_TARGET == 'main' }
                    }
                }
            }
            steps {
                sh """
                    printf '%s' "${DOCKERHUB_CREDS_PSW}" | docker login -u "${DOCKERHUB_CREDS_USR}" --password-stdin
                    docker build -t ${IMAGE_NAME}:latest -t ${IMAGE_NAME}:${BUILD_NUMBER} .
                    docker push ${IMAGE_NAME}:latest
                    docker push ${IMAGE_NAME}:${BUILD_NUMBER}
                """
            }
        }
    }

    post {
    always {
        script {
            def status = currentBuild.currentResult ?: 'SUCCESS'
            def icon = status == 'SUCCESS' ? '✅' : (status == 'UNSTABLE' ? '⚠️' : '❌')
            def commit = sh(script: 'git rev-parse --short HEAD', returnStdout: true).trim()
            def author = sh(script: "git log -1 --pretty=format:'%an'", returnStdout: true).trim()

            def message = """${icon} **${status}**: ${env.JOB_NAME} #${env.BUILD_NUMBER}
- Branch: ${env.BRANCH_NAME ?: 'n/a'}
- Commit: ${commit} by ${author}
- [Build link](${env.BUILD_URL})"""

            writeJSON file: 'webex-payload.json', json: [
                roomId  : env.WEBEX_ROOM_ID,
                markdown: message
            ]

            sh '''
                curl -sS -X POST https://webexapis.com/v1/messages \
                  -H "Authorization: Bearer $WEBEX_BOT_TOKEN" \
                  -H "Content-Type: application/json" \
                  -d @webex-payload.json || true
            '''
        }
        sh 'docker logout || true'
    }
}
