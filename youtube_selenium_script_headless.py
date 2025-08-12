from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.common.keys import Keys
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.chrome.options import Options
from webdriver_manager.chrome import ChromeDriverManager
from selenium.webdriver.chrome.service import Service
import time

def search_and_play_youtube_video():
    chrome_options = Options()
    chrome_options.add_argument("--headless")
    chrome_options.add_argument("--no-sandbox")
    chrome_options.add_argument("--disable-dev-shm-usage")
    chrome_options.add_argument("--disable-gpu")
    chrome_options.add_argument("--disable-extensions")
    chrome_options.add_argument("--disable-plugins")
    chrome_options.add_argument("--disable-web-security")
    chrome_options.add_argument("--disable-features=VizDisplayCompositor")
    chrome_options.add_argument("--remote-debugging-port=9222")
    chrome_options.add_argument("--window-size=1920,1080")
    chrome_options.add_argument("--user-agent=Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36")
    
    service = Service("/usr/local/bin/chromedriver")
    driver = webdriver.Chrome(service=service, options=chrome_options)
    
    try:
        print("Navigating to YouTube...")
        driver.get("https://www.youtube.com")
        
        wait = WebDriverWait(driver, 10)
        
        print("Looking for search box...")
        search_box = wait.until(EC.presence_of_element_located((By.NAME, "search_query")))
        search_box.clear()
        search_box.send_keys("computer donation program")
        search_box.send_keys(Keys.RETURN)
        
        print("Searching for 'computer donation program'...")
        time.sleep(3)
        
        print("Looking for videos from 'Kids Longhorn' channel...")
        video_found = False
        
        video_selectors = [
            "div#contents ytd-video-renderer",
            "ytd-video-renderer",
            "div[class*='video-renderer']",
            ".ytd-item-section-renderer ytd-video-renderer"
        ]
        
        videos = []
        for selector in video_selectors:
            videos = driver.find_elements(By.CSS_SELECTOR, selector)
            if videos:
                print(f"Found {len(videos)} videos using selector: {selector}")
                break
        
        if not videos:
            print("No videos found with any selector. Trying to get page source...")
            page_source = driver.page_source
            if "Kids Longhorn" in page_source:
                print("Found 'Kids Longhorn' in page source!")
            else:
                print("'Kids Longhorn' not found in page source")
            print("Available video containers on page:")
            all_containers = driver.find_elements(By.CSS_SELECTOR, "div[id*='content'], div[class*='video'], ytd-video-renderer, div[class*='renderer']")
            print(f"Found {len(all_containers)} potential containers")
        else:
            print("Checking if 'Kids Longhorn' exists in page source...")
            page_source = driver.page_source
            if "Kids Longhorn" in page_source:
                print("Found 'Kids Longhorn' in page source!")
            else:
                print("'Kids Longhorn' not found in page source")
        
        for video in videos:
            try:
                channel_element = None
                channel_name = ""
                
                xpath_selectors = [
                    ".//ytd-channel-name//a",
                    ".//a[contains(@href, '/@')]",
                    ".//div[@id='channel-info']//a",
                    ".//div[@id='metadata']//ytd-channel-name//a"
                ]
                
                for xpath in xpath_selectors:
                    try:
                        channel_element = video.find_element(By.XPATH, xpath)
                        channel_name = channel_element.text.strip()
                        if channel_name:
                            break
                    except:
                        continue
                
                if not channel_name:
                    css_selectors = [
                        "ytd-channel-name a",
                        "a[href*='/@']",
                        ".ytd-channel-name a"
                    ]
                    
                    for selector in css_selectors:
                        try:
                            channel_element = video.find_element(By.CSS_SELECTOR, selector)
                            channel_name = channel_element.text.strip()
                            if channel_name:
                                break
                        except:
                            continue
                
                print(f"Found video from channel: '{channel_name}'")
                
                if len([v for v in videos if videos.index(v) < 3]) > videos.index(video):
                    try:
                        video_html = video.get_attribute('innerHTML')
                        if 'Kids Longhorn' in video_html:
                            print(f"DEBUG: Found 'Kids Longhorn' in video HTML!")
                        if 'kidslonghorn' in video_html.lower():
                            print(f"DEBUG: Found 'kidslonghorn' in video HTML!")
                    except:
                        pass
                
                video_html = video.get_attribute('innerHTML')
                has_kids_longhorn = ("Kids Longhorn" in channel_name or 
                                   "kidslonghorn" in video_html.lower() or 
                                   "@kidslonghorn3971" in video_html)
                
                if has_kids_longhorn:
                    print(f"Found video from Kids Longhorn channel!")
                    
                    title_element = video.find_element(By.CSS_SELECTOR, "a#video-title")
                    video_title = title_element.text.strip()
                    print(f"Video title: {video_title}")
                    
                    title_element.click()
                    video_found = True
                    break
                    
            except Exception as e:
                print(f"Error processing video: {e}")
                continue
        
        if not video_found:
            print("Could not find a video from 'Kids Longhorn' channel in the search results.")
            print("Available channels in search results:")
            for video in videos[:5]:  # Show first 5 results
                try:
                    channel_name = ""
                    xpath_selectors = [
                        ".//ytd-channel-name//a",
                        ".//a[contains(@href, '/@')]",
                        ".//div[@id='channel-info']//a",
                        ".//div[@id='metadata']//ytd-channel-name//a"
                    ]
                    
                    for xpath in xpath_selectors:
                        try:
                            channel_element = video.find_element(By.XPATH, xpath)
                            channel_name = channel_element.text.strip()
                            if channel_name:
                                break
                        except:
                            continue
                    
                    if not channel_name:
                        css_selectors = [
                            "ytd-channel-name a",
                            "a[href*='/@']",
                            ".ytd-channel-name a"
                        ]
                        
                        for selector in css_selectors:
                            try:
                                channel_element = video.find_element(By.CSS_SELECTOR, selector)
                                channel_name = channel_element.text.strip()
                                if channel_name:
                                    break
                            except:
                                continue
                    
                    title_element = video.find_element(By.CSS_SELECTOR, "a#video-title")
                    video_title = title_element.text.strip()
                    print(f"  - '{channel_name}': {video_title}")
                except:
                    continue
            return
        
        print("Waiting for video to load...")
        time.sleep(5)
        
        print("Looking for play button...")
        try:
            play_button = driver.find_element(By.CSS_SELECTOR, "button.ytp-large-play-button")
            if play_button.is_displayed():
                play_button.click()
                print("Clicked play button - video should be playing!")
            else:
                print("Video appears to be already playing or play button not visible.")
        except:
            print("Play button not found - video might already be playing.")
        
        time.sleep(3)
        
        print("Script completed successfully!")
        print("Video from Kids Longhorn channel should now be playing.")
        
    except Exception as e:
        print(f"An error occurred: {e}")
        
    finally:
        driver.quit()
        print("Browser closed.")

if __name__ == "__main__":
    search_and_play_youtube_video()
