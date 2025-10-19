from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.chrome.options import Options
import time

BASE = "http://<MANAGER_IP>/"  # replace <MANAGER_IP> after deployment

opts = Options()
opts.headless = True
driver = webdriver.Chrome(options=opts)

try:
    driver.get(BASE)
    time.sleep(1)
    driver.find_element(By.LINK_TEXT, "Register").click()
    time.sleep(1)
    driver.find_element(By.NAME, "username").send_keys("IT750")
    driver.find_element(By.NAME, "password").send_keys("2022PE0000")
    driver.find_element(By.TAG_NAME, "button").click()
    time.sleep(1)
    driver.get(BASE)
    driver.find_element(By.NAME, "username").send_keys("IT750")
    driver.find_element(By.NAME, "password").send_keys("2022PE0000")
    driver.find_element(By.TAG_NAME, "button").click()
    time.sleep(1)
    assert "Hello IT750 How are you" in driver.page_source
    print("Selenium test passed")
finally:
    driver.quit()
