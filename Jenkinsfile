
pipeline {
    agent { any }
    triggers {
        cron(env.BRANCH_NAME == 'master' ? '30 13 * * *' : '')
    }
    environment {
        NEXUS_CREDENTIAL_ID = 'xxxxxx'
        INFRA_NEXUS_URL     = 'xxxxxx'
        JENKINS_UID         = sh(script: 'id -u', returnStdout: true).trim()
        JENKINS_GID         = sh(script: 'id -g', returnStdout: true).trim()
        DOCKER_BUILD_ARGS   = "--build-arg builder_uid=${JENKINS_UID} " +
                              "--build-arg builder_gid=${JENKINS_GID}"
        AWS_DEFAULT_REGION  = 'us-east-1'
    }
    options {
        office365ConnectorWebhooks([[
            url: 'xxxxx',
            name: 'Pipeline Alerts Teams Notifications',
            startNotification: false,
            notifySuccess: false,
            notifyAborted: false,
            notifyNotBuilt: false,
            notifyUnstable: true,
            notifyFailure: true,
            notifyBackToNormal: true,
            notifyRepeatedFailure: true,
            timeout: 30000,
            ]]
        )
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '21', artifactNumToKeepStr: '30'))
    }
    stages {
        stage('Dry Run Config') {
            steps {
                script {
                    env.CC_DRY_RUN_PARAM = "${env.BRANCH_NAME == 'master' ? '' : '--dryrun'}"
                    echo "CC_DRY_RUN_PARAM set to: ${env.CC_DRY_RUN_PARAM}"
                }
            }
        }
        stage('Validate Cloud Custodian Code') {
            agent {
                dockerfile {
                    filename 'containers/cloud_custodian/Dockerfile'
                    registryUrl "https://${env.INFRA_NEXUS_URL}"
                    registryCredentialsId "${env.NEXUS_CREDENTIAL_ID}"
                    additionalBuildArgs "${env.DOCKER_BUILD_ARGS}"
                }
            }
            steps {
                script {
                    sh '''
                        set -e
                        custodian version
                        custodian validate configs/path/to/file.yml
                    '''
                }
            }
        }
        stage('CC Checks') {
            matrix {
                axes {
                    axis {
                        name 'NAME'
                        values 'VALUE'
                    }
                }
                stages {
                    stage('C7N Checks') {
                        agent {
                            dockerfile {
                                filename 'containers/cloud_custodian/Dockerfile'
                                registryUrl "https://${env.INFRA_NEXUS_URL}"
                                registryCredentialsId "${env.NEXUS_CREDENTIAL_ID}"
                                additionalBuildArgs "${env.DOCKER_BUILD_ARGS}"
                                label "${NAME}"
                            }
                        }
                        steps {
                            script {
                                sh """
                                    set -e
                                    custodian run ${env.CC_DRY_RUN_PARAM} --output-dir=path_to_file-${NAME} configs/path/to/file.yml
                                """
                            }
                        }
                        post {
                            always {
                                archiveArtifacts artifacts: 'path_to_filey*/**', fingerprint: true
                                cleanWs(deleteDirs:true, disableDeferredWipeout: true)
                            }
                        }
                    }
                }
            }
        }
    }
    post {
        cleanup {
            cleanWs(deleteDirs:true, disableDeferredWipeout: true)

            //clean the executors
            script {
                node('agent-name') {
                    deleteDir()
                }
            }
        }
    }
}
