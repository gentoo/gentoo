# Copyright 2025-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="AWS SDK for C++"
HOMEPAGE="https://github.com/aws/aws-sdk-cpp"
SRC_URI="https://github.com/aws/aws-sdk-cpp/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"

inherit cmake

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"

# BUILD_ONLY lists
declare -g -A AWS_GROUPS=(
	[analytics]="amp;amplify;amplifybackend;amplifygen3;amplifyuibuilder;appflow;appintegrations;athena;cleanrooms;cleanroomsml;cloudsearch;cloudsearchdomain;databrew;dataexchange;datapipeline;datazone;dsql;entityresolution;firehose;forecast;forecastquery;glue;kafka;kafkaconnect;kinesisanalytics;kinesisanalyticsv2;lakeformation;lookoutequipment;machinelearning;mwaa;mwaa-serverless;omics;pi;quicksight;repostspace"
	[compute]="apigateway;apigatewaymanagementapi;apigatewayv2;apiportal;application-autoscaling;apprunner;appstream;appsync;autoscaling;autoscaling-plans;batch;compute-optimizer;compute-optimizer-automation;ec2;ec2-instance-connect;ecr;ecr-public;ecs;eks;eks-auth;elasticbeanstalk;elasticfilesystem;elasticloadbalancing;elasticloadbalancingv2;elasticmapreduce;elb-proxy;emr-containers;emr-serverless;imagebuilder;lambda;lambda-core;lambda-microvms;lambda-web;lightsail;m2;outposts;s3outposts;states;swf;workspaces-instances"
	[database]="clouddirectory;dax;docdb;docdb-elastic;dynamodb;dynamodbstreams;elasticache;es;keyspaces;memorydb;neptune;neptune-graph;neptunedata;odb;opensearch;opensearchmemory;opensearchserverless;osis;rds;rds-data;redshift;redshift-data;redshift-serverless;sdb;simpledbv2;timestream-influxdb;timestream-query;timestream-write"
	[devops]="artifact;b2bi;cloud9;codeartifact;codebuild;codecatalyst;codecommit;codeconnections;codedeploy;codeguru-reviewer;codeguruprofiler;codepipeline;codestar-connections;codestar-notifications;devicefarm;gamelift;gameliftstreams;keyspacesstreams;mturk-requester;proton;schemas;serverlessrepo"
	[iot]="greengrass;greengrassv2;groundstation;iot;iot-data;iot-jobs-data;iot-managed-integrations;iotdeviceadvisor;iotfleetwise;iotsecuretunneling;iotsitewise;iotthingsgraph;iottwinmaker;iotwireless"
	[management]="AWSMigrationHub;account;appconfig;appconfigcloudextension;appconfigdata;application-insights;application-signals;applicationcostprofiler;appmonetization;bcm-dashboards;bcm-data-exports;bcm-pricing-calculator;bcm-recommended-actions;billing;billingconductor;budgets;ce;cloudcontrol;cloudextensions;cloudformation;cloudtrail;cloudtrail-data;controlcatalog;controltower;cost-optimization-hub;cur;discovery;dlm;dms;drs;fms;invoicing;launch-wizard;license-manager;license-manager-linux-subscriptions;license-manager-user-subscriptions;marketplace-agreement;marketplace-catalog;marketplace-deployment;marketplace-discovery;marketplace-entitlement;marketplace-reporting;marketplacecommerceanalytics;meteringmarketplace;mgn;migration-hub-refactor-spaces;migrationhub-config;migrationhuborchestrator;migrationhubstrategy;mpa;organizations;partnercentral-account;partnercentral-analytics;partnercentral-benefits;partnercentral-channel;partnercentral-marketing;partnercentral-revenue-measurement;partnercentral-selling;pricing-plan-manager;ram;resource-explorer-2;resource-groups;resourcegroupstaggingapi;savingsplans;service-quotas;servicecatalog;servicecatalog-appregistry;ssm;ssm-contacts;ssm-guiconnect;ssm-incidents;ssm-quicksetup;ssm-sap;startups;supplychain;support;support-app;taxsettings;workspaces;workspaces-thin-client;workspaces-web"
	[media]="deadline;elementalinference;ivs;ivs-realtime;ivschat;kinesis;kinesis-video-archived-media;kinesis-video-media;kinesis-video-signaling;kinesis-video-webrtc-storage;kinesisvideo;mediaconnect;mediaconvert;medialive;mediatailor;voice-id"
	[messaging]="chatbot;chime;chime-sdk-identity;chime-sdk-media-pipelines;chime-sdk-meetings;chime-sdk-messaging;chime-sdk-voice;connect;connect-contact-lens;connectcampaigns;connectcampaignsv2;connectcases;connectparticipant;connectscheduling;customer-profiles;email;endusermessaging;eventbridge;eventbridgev2;mailmanager;mq;notifications;notificationscontacts;pinpoint;pinpoint-email;pinpoint-sms-voice-v2;pipes;rum;scheduler;sesv2;sms-voice;sns;socialmessaging;sqs;sustainability;uxc;wickr;wisdom;workmail;workmailmessageflow"
	[ml]="agent-discovery;agent-registry;agent-registry-control;bedrock;bedrock-agent;bedrock-agent-runtime;bedrock-agentcore;bedrock-agentcore-control;bedrock-data-automation;bedrock-data-automation-runtime;bedrock-runtime;comprehend;comprehendmedical;context;frauddetector;kendra;kendra-ranking;lex;lex-models;lexv2-models;lexv2-runtime;medical-imaging;payments;personalize;personalize-events;personalize-runtime;polly;qapps;qbusiness;qconnect;rekognition;sagemaker;sagemaker-a2i-runtime;sagemaker-edge;sagemaker-featurestore-runtime;sagemaker-gateway-runtime;sagemaker-geospatial;sagemaker-inference-router-runtime;sagemaker-metrics;sagemaker-runtime;sagemaker-runtime-http2;sagemakerjobruntime;sagemakertrainingsessionruntime;textract;transcribe;transcribestreaming;translate"
	[monitor]="aiops;appfabric;cloudwatchomni;config;devops-agent;devops-guru;fis;grafana;health;healthlake;inspector;inspector-scan;inspector2;internetmonitor;logs;monitoring;oam;observabilityadmin;resiliencehub;resiliencehubv2;security-ir;synthetics;trustedadvisor;wellarchitected;xray"
	[networking]="appmesh;arc-region-switch;arc-zonal-shift;cloudfront;cloudfront-keyvaluestore;directconnect;geo-maps;geo-places;geo-routes;globalaccelerator;interconnect;location;network-firewall;network-security-manager;networkflowmonitor;networkmanager;networkmonitor;route53;route53-recovery-cluster;route53-recovery-control-config;route53-recovery-readiness;route53domains;route53globalresolver;route53profiles;route53resolver;rtbfabric;servicediscovery;vpc-lattice"
	[security]="abuse-signal;accessanalyzer;account-access;account-access-runtime;acm;acm-pca;assurance;auditmanager;cloudhsm;cloudhsmv2;coda;coda-access;codeguru-security;continuum;credentialbroker;credentialbroker-control;detective;directory-service-data;guardduty;iam;iam-toolbox;macie2;payment-cryptography;payment-cryptography-data;pca-connector-ad;pca-connector-scep;pcs;rolesanywhere;secretsmanager;securityagent;securityhub;securitylake;shield;signer;signer-data;signin;sso;sso-admin;supportauthz;verifiedpermissions;waf;waf-regional;wafv2"
	[storage]="awstransfer;backup;backup-external;backup-gateway;backupsearch;datasync;ebs;fsx;glacier;importexport;mediapackage;mediapackage-vod;mediapackagev2;mediastore;mediastore-data;rbin;s3;s3-crt;s3control;s3files;s3tables;s3vectors;snow-device-management;snowball;storagegateway;workdocs"
	[uncategorized]="braket;connecthealth;ds;evs;freetier;managedblockchain;managedblockchain-query;nova-act"
)
declare -g AWS_ALWAYS="core;cognito-identity;cognito-idp;cognito-sync;events;identitystore;kms;pricing;sso-oidc;sts"

IUSE="${!AWS_GROUPS[*]}"

DEPEND=">=dev-cpp/aws-crt-cpp-0.44.8:=
	dev-libs/aws-c-auth:=
	dev-libs/aws-c-common:=
	dev-libs/aws-c-compression:=
	dev-libs/aws-c-event-stream:=
	dev-libs/aws-c-http:=
	dev-libs/aws-c-io:=
	dev-libs/aws-c-mqtt:=
	dev-libs/aws-c-s3:=
	dev-libs/aws-c-sdkutils:=
	dev-libs/aws-checksums:=
	net-misc/curl:=
	virtual/zlib:="
RDEPEND="${DEPEND}"
BDEPEND="dev-libs/aws-c-common"

src_configure() {
	local mybuildtargets="$AWS_ALWAYS"

	local g
	for g in "${!AWS_GROUPS[@]}"; do
		if use "${g}"; then
			mybuildtargets+=";${AWS_GROUPS[$g]}"
		fi
	done

	local mycmakeargs=(
		-DLEGACY_BUILD=ON
		-DBUILD_DEPS=OFF # disable embedded 3rd-party repositories.
		-DBUILD_ONLY="${mybuildtargets}"
		-DAWS_SDK_WARNINGS_ARE_ERRORS=OFF
	)

	cmake_src_configure
}
