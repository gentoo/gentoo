# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYPI_VERIFY_REPO=https://github.com/aws-cloudformation/cfn-lint
PYTHON_COMPAT=( python3_{12..14} )

inherit distutils-r1 pypi

DESCRIPTION="CloudFormation Linter"
HOMEPAGE="
	https://github.com/aws-cloudformation/cfn-lint/
	https://pypi.org/project/cfn-lint/
"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64 ~riscv"

RDEPEND="
	dev-python/jsonpatch[${PYTHON_USEDEP}]
	>=dev-python/jschema-to-python-1.2.3[${PYTHON_USEDEP}]
	<dev-python/jsonschema-5[${PYTHON_USEDEP}]
	>=dev-python/jsonschema-3.0[${PYTHON_USEDEP}]
	dev-python/junit-xml[${PYTHON_USEDEP}]
	<dev-python/networkx-4[${PYTHON_USEDEP}]
	>=dev-python/pyyaml-6.0.4[${PYTHON_USEDEP}]
	>=dev-python/regex-2021.7.1[${PYTHON_USEDEP}]
	>=dev-python/sarif-om-1.0.4[${PYTHON_USEDEP}]
	>=dev-python/sympy-1.14.0[${PYTHON_USEDEP}]
"
BDEPEND="
	>=dev-python/setuptools-77.0.3[${PYTHON_USEDEP}]
	test? (
		dev-python/botocore[${PYTHON_USEDEP}]
		dev-python/defusedxml[${PYTHON_USEDEP}]
	)
"

EPYTEST_PLUGINS=()
distutils_enable_tests pytest

python_test() {
	local EPYTEST_IGNORE=(
		# missing files
		test/unit/scripts/
	)
	local EPYTEST_DESELECT=(
		# different line wrapping somehow
		test/unit/module/template/test_template.py::TestTemplate::test_build_graph
		# requires git repo
		test/unit/module/maintenance/test_update_documentation.py::TestUpdateDocumentation::test_update_docs
		# crashes on 3.12+, probably pygraphviz
		test/unit/module/test_api.py::TestLintByConfig::test_graph
		# upstream maintenance tests
		test/unit/module/maintenance/
		# Internet
		test/unit/module/schema/test_manager.py::TestUpdateResourceSchemas::test_update_force
		# TODO
		test/unit/module/template/test_getatts.py::TestGetAtts::test_getatt_resource_with_list
		'test/unit/rules/resources/ssm/test_document.py::test_keyword_registration[A Command document still needs a schemaVersion-resources4-expected4]'
		'test/unit/rules/resources/ssm/test_document.py::test_keyword_registration[Content from a Fn::If validates each branch-resources3-expected3]'
		'test/unit/module/context/test_resource.py::test_attributes_type'
		'test/unit/module/context/test_resource.py::test_sam_webfunction_getatts'
		'test/unit/rules/functions/test_getatt.py::test_validate[Invalid GetAtt on a SAM WebFunction rejects attributes outside the generated resource-instance3-schema3-template3-child_rules3-expected3]'
		'test/unit/rules/functions/test_getatt.py::test_validate[Valid GetAtt on a SAM WebFunction for State-instance2-schema2-template2-child_rules2-expected2]'
		'test/unit/rules/functions/test_getatt.py::test_validate[Valid GetAtt on a SAM WebFunction resolves against the generated Lambda WebFunction-instance1-schema1-template1-child_rules1-expected1]'
		'test/unit/rules/functions/test_getatt_format.py::test_validate[Invalid GetAtt on a SAM WebFunction with a different format-instance1-schema1-expected1]'
		'test/unit/rules/functions/test_getatt_format.py::test_validate[Invalid GetAtt to a SAM WebFunction with a bad format-instance19-schema19-expected19]'
		'test/unit/rules/functions/test_getatt_format.py::test_validate[Valid GetAtt on a SAM WebFunction resolves against the generated type-instance0-schema0-expected0]'
		'test/unit/rules/functions/test_getatt_format.py::test_validate[Valid GetAtt to a SAM WebFunction with a matching format-instance18-schema18-expected18]'
		'test/unit/rules/functions/test_getatt_format.py::test_validate[Valid GetAtt to a SAM WebFunction with no format in the destination-instance17-schema17-expected17]'
		'test/unit/rules/functions/test_getatt_serverless_webfunction.py'
		'test/unit/rules/resources/emr/test_cluster_instance_type_config_instance_type_enum.py::test_keywords[Invalid core instance fleet-AWS::EMR::Cluster-properties1-expected1]'
		'test/unit/rules/resources/emr/test_cluster_instance_type_config_instance_type_enum.py::test_keywords[Invalid core instance group-AWS::EMR::Cluster-properties0-expected0]'
		'test/unit/rules/resources/emr/test_cluster_instance_type_config_instance_type_enum.py::test_keywords[Invalid instance fleet config-AWS::EMR::InstanceFleetConfig-properties7-expected7]'
		'test/unit/rules/resources/emr/test_cluster_instance_type_config_instance_type_enum.py::test_keywords[Invalid instance group config-AWS::EMR::InstanceGroupConfig-properties6-expected6]'
		'test/unit/rules/resources/emr/test_cluster_instance_type_config_instance_type_enum.py::test_keywords[Invalid primary instance fleet-AWS::EMR::Cluster-properties3-expected3]'
		'test/unit/rules/resources/emr/test_cluster_instance_type_config_instance_type_enum.py::test_keywords[Invalid primary instance group-AWS::EMR::Cluster-properties2-expected2]'
		'test/unit/rules/resources/emr/test_cluster_instance_type_config_instance_type_enum.py::test_keywords[Invalid task instance fleets-AWS::EMR::Cluster-properties5-expected5]'
		'test/unit/rules/resources/emr/test_cluster_instance_type_config_instance_type_enum.py::test_keywords[Invalid task instance groups-AWS::EMR::Cluster-properties4-expected4]'
		test/unit/module/conditions/test_conditions_find_in_map.py::TestFindInMapPrimaryIdentifiers::test_e3019_region_keyed_conditions
	)

	# from pyproject.toml
	local -x AWS_DEFAULT_REGION=us-east-1
	epytest test/unit
}
