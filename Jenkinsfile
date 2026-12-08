
pipeline {
    agent any

    options {
    skipDefaultCheckout(true)
    }

    environment {
        NEXUS_URL  = 'http://172.31.22.186:8081'
        NEXUS_REPO = 'nodejs-hosted'
    }

    stages {

        stage('Clean Workspace') {
            steps {
                echo 'Cleaning Jenkins workspace'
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
                echo 'Checking Node.js and npm versions'
                sh '''
                    node -v
                    npm -v
                '''
            }
        }

        stage('Install Dependencies') {
            steps {
                echo 'Installing project dependencies'
                sh 'npm install'
            }
        }

        stage('Run Unit Tests') {
            steps {
                echo 'Executing JavaScript unit tests'
                sh 'npm test'
            }
        }

        stage('Run Node Application') {
            steps {
                echo 'Running Node.js application'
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
                echo 'Creating JavaScript build artifact'
                sh 'npm run build'
            }
        }

        stage('Verify Artifact') {
            steps {
                echo 'Verifying build artifact'
                sh '''
                    if [ -f dist/app.js ]; then
                        echo "Build artifact exists"
                        ls -lh dist/app.js
                    else
                        echo "Build artifact not found"
                        exit 1
                    fi
                '''
            }
        }

        

stage('Package Node.js Project') {
    steps {
        echo 'Creating Node.js project archive'

        sh '''
            ARTIFACT_NAME="nodejs-project-${BUILD_NUMBER}.tar.gz"

            tar -czf "/tmp/$ARTIFACT_NAME" \
                --exclude='./node_modules' \
                --exclude='./.git' \
                -C "$WORKSPACE" .

            cp "/tmp/$ARTIFACT_NAME" "$WORKSPACE/$ARTIFACT_NAME"

            rm -f "/tmp/$ARTIFACT_NAME"

            echo "Artifact created successfully"
            ls -lh "$WORKSPACE/$ARTIFACT_NAME"
        '''
    }
}



        stage('Archive Artifacts') {
            steps {
                archiveArtifacts artifacts: 'nodejs-project-*.tar.gz,dist/**',
                                 fingerprint: true
            }
        }

        stage('Nexus Upload') {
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

                        ARTIFACT_NAME="nodejs-project-${BUILD_NUMBER}.tar.gz"

                        echo "Uploading Node.js project to Nexus..."

                        curl --fail --show-error \
                            -u "$NEXUS_USER:$NEXUS_PASSWORD" \
                            --upload-file "$ARTIFACT_NAME" \
                            "$NEXUS_URL/repository/$NEXUS_REPO/$ARTIFACT_NAME"

                        echo "Node.js artifact uploaded successfully!"
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'Node.js CI/CD Pipeline completed successfully!'
        }

        failure {
            echo 'Node.js pipeline failed. Check console output.'
        }

        always {
            echo 'Jenkins pipeline execution completed.'
        }
    }
}
