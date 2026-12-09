//This file for Pipeline job
pipeline {
    agent any

    options {
        skipDefaultCheckout(true)
    }

    environment {
        NEXUS_URL  = 'http://172.31.22.186:8081'
        NEXUS_REPO = 'nodejs-npm-hosted'
    }

    stages {

        stage('Clean Workspace') {
            steps {
                cleanWs()
            }
        }

        stage('Git Checkout') {
            steps {
                git branch: 'main',
                    url: 'https://github.com/premkumarvarkala-ui/Nodejs-jenkins-demo.git'
            }
        }

        stage('Node Version') {
            steps {
                sh '''
                    node -v
                    npm -v
                '''
            }
        }

        stage('Install Dependencies') {
            steps {
                sh 'npm install'
            }
        }

        stage('Run Unit Tests') {
            steps {
                sh 'npm test'
            }
        }

        stage('Run Node Application') {
            steps {
                sh '''
                    node -e "const app = require('./src/app');
                    console.log('Addition:', app.add(10, 20));
                    console.log('Subtraction:', app.subtract(20, 10));
                    console.log('Multiplication:', app.multiply(5, 5));"
                '''
            }
        }

        stage('Create Build Artifact') {
            steps {
                sh 'npm run build'
            }
        }

        stage('Verify Build') {
            steps {
                sh '''
                    test -f dist/app.js
                    echo "Build artifact verified"
                    ls -lh dist/app.js
                '''
            }
        }

        stage('Set Package Version') {
            steps {
                sh '''
                    npm version "1.0.${BUILD_NUMBER}" \
                        --no-git-tag-version \
                        --ignore-scripts

                    echo "Package version:"
                    npm pkg get name version
                '''
            }
        }

        stage('Verify npm Package') {
            steps {
                sh 'npm pack --dry-run'
            }
        }

        stage('Archive Build') {
            steps {
                archiveArtifacts artifacts: 'dist/**',
                                 fingerprint: true
            }
        }

        stage('Publish to Nexus npm') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'nexus-credentials',
                        usernameVariable: 'NEXUS_USER',
                        passwordVariable: 'NEXUS_PASSWORD'
                    )
                ]) {
                    sh '''
                        set +x
                        set -e

                        trap 'rm -f .npmrc' EXIT

                        NEXUS_AUTH=$(printf '%s' \
                            "$NEXUS_USER:$NEXUS_PASSWORD" \
                            | base64 | tr -d '\\n')

                        cat > .npmrc <<EOF
registry=${NEXUS_URL}/repository/${NEXUS_REPO}/
always-auth=true
//172.31.22.186:8081/repository/${NEXUS_REPO}/:_auth=${NEXUS_AUTH}
EOF

                        echo "Publishing npm package to Nexus..."

                        npm publish \
                            --registry="${NEXUS_URL}/repository/${NEXUS_REPO}/"

                        echo "npm package published successfully!"
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'Node.js npm package published successfully!'
        }

        failure {
            echo 'Pipeline failed. Check Jenkins console output.'
        }

        always {
            echo 'Jenkins pipeline execution completed.'
        }
    }
}
