import unittest


class TestCommitWatchDummy(unittest.TestCase):
    """Dummy unit tests to verify the Jenkins CI/CD test stage."""

    def test_pipeline_math_check(self):
        expected_exit_code = 0
        actual_exit_code = 0
        self.assertEqual(expected_exit_code, actual_exit_code)

    def test_build_status_string(self):
        status = "SUCCESS"
        self.assertIn(status, ["SUCCESS", "FAILURE"])

    # Uncomment this test temporarily when you want to demo a failing build in Jenkins/Webex:
     # def test_intentional_failure_demo(self):
     #     self.assertEqual(1, 2, "Simulated test failure for CI/CD demo")
