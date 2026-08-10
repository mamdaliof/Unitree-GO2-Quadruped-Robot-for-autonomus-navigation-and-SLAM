import os
import json
import unittest

class TestGo2Config(unittest.TestCase):
    def setUp(self):
        self.config_path = "go2_config.json"
        
        # If the file doesn't exist, create a temporary default configuration for validation tests
        if not os.path.exists(self.config_path):
            self.default_config = {
                "sensors": {
                    "active_lidars": "L2",
                    "l2_lidar_model": "Hesai-XT16",
                    "l2_lidar_ip": "192.168.123.201"
                },
                "system": {
                    "slam_backend": "Point-LIO",
                    "jetson_ip": "192.168.8.122"
                }
            }
            with open(self.config_path, 'w') as f:
                json.dump(self.default_config, f, indent=4)
            self.created_temp = True
        else:
            self.created_temp = False

    def tearDown(self):
        # Clean up the temporary file if created by setUp
        if self.created_temp and os.path.exists(self.config_path):
            os.remove(self.config_path)

    def test_json_validity(self):
        """Verify the configuration file is valid JSON."""
        self.assertTrue(os.path.exists(self.config_path), "go2_config.json does not exist")
        try:
            with open(self.config_path, 'r') as f:
                config = json.load(f)
            self.assertIsInstance(config, dict)
        except json.JSONDecodeError as e:
            self.fail(f"go2_config.json contains invalid JSON: {e}")

    def test_required_keys(self):
        """Verify config contains required sections."""
        with open(self.config_path, 'r') as f:
            config = json.load(f)
        
        self.assertIn("sensors", config, "Missing 'sensors' section in config")
        self.assertIn("system", config, "Missing 'system' section in config")

        sensors = config["sensors"]
        self.assertIn("active_lidars", sensors, "Missing 'active_lidars' key in sensors section")
        
        system = config["system"]
        self.assertIn("slam_backend", system, "Missing 'slam_backend' key in system section")
        self.assertIn("jetson_ip", system, "Missing 'jetson_ip' key in system section")

    def test_valid_options(self):
        """Verify values match expected choices."""
        with open(self.config_path, 'r') as f:
            config = json.load(f)
        
        sensors = config["sensors"]
        self.assertIn(sensors["active_lidars"], ["L1", "L2", "both"], "active_lidars must be 'L1', 'L2', or 'both'")
        if sensors["active_lidars"] == "L2":
            self.assertEqual(sensors.get("l2_lidar_model"), "Hesai-XT16", "L2 model must be Hesai-XT16")
        
        system = config["system"]
        self.assertIn(system["slam_backend"], ["Point-LIO", "A-LOAM"], "slam_backend must be 'Point-LIO' or 'A-LOAM'")

if __name__ == "__main__":
    unittest.main()
