# Makefile for IronDome security monitoring tool

.PHONY: install uninstall clean run test

VENV = venv
PYTHON = python3
PIP = $(VENV)/bin/pip
IRONDOME_DIR = /opt/irondome
CONFIG_DIR = /etc/irondome
LOG_DIR = /var/log/irondome
SYSTEMD_DIR = /etc/systemd/system

install: $(VENV)/bin/activate
	sudo mkdir -p $(IRONDOME_DIR) $(CONFIG_DIR) $(LOG_DIR)
	sudo cp irondome.py $(IRONDOME_DIR)/
	sudo cp requirements.txt $(IRONDOME_DIR)/
	sudo $(PIP) install -r $(IRONDOME_DIR)/requirements.txt
	sudo chmod +x $(IRONDOME_DIR)/irondome.py
	sudo ln -sf $(IRONDOME_DIR)/irondome.py /usr/local/bin/irondome
	@echo "Installation complete. Run with: sudo irondome <directory>"

$(VENV)/bin/activate:
	$(PYTHON) -m venv $(VENV)
	$(PIP) install --upgrade pip
	$(PIP) install -r requirements.txt

uninstall:
	sudo rm -rf $(IRONDOME_DIR) $(CONFIG_DIR)
	sudo rm -f /usr/local/bin/irondome
	sudo rm -f $(SYSTEMD_DIR)/irondome.service
	@echo "IronDome has been uninstalled"

clean:
	rm -rf $(VENV)
	find . -type d -name "__pycache__" -exec rm -rf {} +

run:
	sudo $(PYTHON) irondome.py /path/to/monitor

test:
	$(PYTHON) -m pytest tests/

service:
	@echo "[Unit]\nDescription=IronDome Security Monitor\nAfter=network.target\n\n[Service]\nType=simple\nExecStart=/usr/local/bin/irondome /path/to/monitor\nRestart=always\n\n[Install]\nWantedBy=multi-user.target" | sudo tee $(SYSTEMD_DIR)/irondome.service > /dev/null
	sudo systemctl daemon-reload
	@echo "Systemd service file created. Edit /path/to/monitor before enabling"

