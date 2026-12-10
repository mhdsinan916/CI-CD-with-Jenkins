pipeline {

    agent none

    options {
        timestamps()
        disableConcurrentBuilds()
        skipDefaultCheckout(true)

        buildDiscarder(
            logRotator(
                numToKeepStr: '15',
                artifactNumToKeepStr: '10'
            )
        )

        timeout(time: 60, unit: 'MINUTES')
    }

    environment {

        IMAGE_NAME = 'mhdsinan111/enterprise-app'

        STAGING_HOST = '10.0.0.4'

        PRODUCTION_HOST = '10.2.0.4'

    }

    stages {

        stage('Build and Publish') {

            agent {
                label 'linux && docker && maven'
            }

            stages {

                stage('Checkout') {

                    steps {

                        checkout scm

                        script {

                            env.GIT_SHORT_COMMIT = sh(
                                script: 'git rev-parse --short HEAD',
                                returnStdout: true
                            ).trim()

                            env.IMAGE_TAG =
                                "${env.BUILD_NUMBER}-${env.GIT_SHORT_COMMIT}"

                            env.DEPLOY_IMAGE =
                                "${env.IMAGE_NAME}:${env.IMAGE_TAG}"

                        }

                    }

                }

                stage('Compile') {

                    steps {

                        sh 'mvn -B clean compile'

                    }

                }

                stage('Unit Testing') {

                    steps {

                        sh 'mvn -B test'

                    }

                    post {

                        always {

                            junit 'target/surefire-reports/*.xml'

                        }

                    }

                }

                stage('Package Application') {

                    steps {

                        sh 'mvn -B package -DskipTests'

                        archiveArtifacts(
                            artifacts: 'target/enterprise-app.jar',
                            fingerprint: true
                        )

                    }

                }

                stage('Build Docker Image') {

                    steps {

                        sh '''
                            docker build \
                                -t "$DEPLOY_IMAGE" .
                        '''

                    }

                }

                stage('Publish Docker Image') {

                    steps {

                        withCredentials([

                            usernamePassword(
                                credentialsId: 'dockerhub-credentials',
                                usernameVariable: 'DOCKER_USER',
                                passwordVariable: 'DOCKER_TOKEN'
                            )

                        ]) {

                            sh '''
                                set +x

                                export DOCKER_CONFIG=$(mktemp -d)

                                trap 'rm -rf "$DOCKER_CONFIG"' EXIT

                                printf '%s' "$DOCKER_TOKEN" | \
                                docker login \
                                    -u "$DOCKER_USER" \
                                    --password-stdin

                                docker push "$DEPLOY_IMAGE"

                                docker logout
                            '''

                        }

                    }

                }

                stage('Store Deployment Script') {

                    steps {

                        stash(
                            name: 'deployment-script',
                            includes: 'scripts/deploy.sh'
                        )

                    }

                }

            }

            post {

                always {

                    sh '''
                        if [ -n "${DEPLOY_IMAGE:-}" ]; then
                            docker image rm "$DEPLOY_IMAGE" || true
                        fi
                    '''

                    deleteDir()

                }

            }

        }

        stage('Deploy to Staging') {

            agent {
                label 'linux && docker && maven'
            }

            steps {

                unstash 'deployment-script'

                sshagent(credentials: ['deployment-ssh-key']) {

                    sh '''
                        ssh -o BatchMode=yes \
                            "deploy@$STAGING_HOST" \
                            bash -s -- \
                            "$DEPLOY_IMAGE" \
                            enterprise-staging \
                            8081 \
                            "$IMAGE_TAG" \
                            < scripts/deploy.sh
                    '''

                }

            }

            post {

                always {

                    deleteDir()

                }

            }

        }

        stage('Staging Validation') {

            agent {
                label 'linux'
            }

            steps {

                sh '''
                    curl -fsS \
                        "http://$STAGING_HOST:8081/actuator/health"

                    VERSION=$(curl -fsS \
                        "http://$STAGING_HOST:8081/version")

                    test "$VERSION" = "$IMAGE_TAG"
                '''

            }

        }

        stage('Production Approval') {

            steps {

                timeout(time: 15, unit: 'MINUTES') {

                    input(
                        message: "Deploy ${env.DEPLOY_IMAGE} to production?",
                        ok: 'Approve Deployment',
                        submitter: 'release-manager'
                    )

                }

            }

        }

        stage('Deploy to Production') {

            agent {
                label 'linux && docker && maven'
            }

            steps {

                unstash 'deployment-script'

                sshagent(credentials: ['deployment-ssh-key']) {

                    sh '''
                        ssh -o BatchMode=yes \
                            "deploy@$PRODUCTION_HOST" \
                            bash -s -- \
                            "$DEPLOY_IMAGE" \
                            enterprise-production \
                            8082 \
                            "$IMAGE_TAG" \
                            < scripts/deploy.sh
                    '''

                }

            }

            post {

                always {

                    deleteDir()

                }

            }

        }

        stage('Production Validation') {

            agent {
                label 'linux'
            }

            steps {

                sh '''
                    curl -fsS \
                        "http://$PRODUCTION_HOST:8082/actuator/health"

                    VERSION=$(curl -fsS \
                        "http://$PRODUCTION_HOST:8082/version")

                    test "$VERSION" = "$IMAGE_TAG"
                '''

            }

        }

    }

    post {

        success {

            echo 'Pipeline completed successfully.'

        }

        failure {

            echo 'Pipeline failed. Review the stage logs.'

        }

        aborted {

            echo 'Pipeline execution was aborted.'

        }

        always {

            echo "Build URL: ${env.BUILD_URL}"

        }

    }

}
