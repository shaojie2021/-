#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
咸鱼店铺商品链接采集器
支持自动处理URL参数、页面滚动、商品链接提取、过滤已售出和重复链接
"""

import re
import time
import json
import logging
from urllib.parse import urlparse, parse_qs, urlencode, urlunparse
from typing import List, Set, Dict, Any, Optional
from dataclasses import dataclass
from datetime import datetime

from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from selenium.common.exceptions import TimeoutException, NoSuchElementException
from bs4 import BeautifulSoup


@dataclass
class ProductInfo:
    """商品信息数据类"""
    title: str
    url: str
    price: str
    seller: str
    is_sold_out: bool = False
    
    def to_dict(self) -> Dict[str, Any]:
        return {
            'title': self.title,
            'url': self.url,
            'price': self.price,
            'seller': self.seller,
            'is_sold_out': self.is_sold_out,
            'collected_at': datetime.now().isoformat()
        }


class GoofishCollector:
    """咸鱼店铺商品采集器"""
    
    def __init__(self, headless: bool = False, wait_time: int = 3):
        """
        初始化采集器
        
        Args:
            headless: 是否无头模式运行
            wait_time: 页面加载等待时间
        """
        self.headless = headless
        self.wait_time = wait_time
        self.driver: Optional[webdriver.Chrome] = None
        self.collected_urls: Set[str] = set()
        
        # 设置日志
        logging.basicConfig(
            level=logging.INFO,
            format='%(asctime)s - %(levelname)s - %(message)s',
            handlers=[
                logging.FileHandler('goofish_collector.log', encoding='utf-8'),
                logging.StreamHandler()
            ]
        )
        self.logger = logging.getLogger(__name__)
    
    def clean_url(self, url: str) -> str:
        """
        清理URL参数，只保留必要的参数
        
        Args:
            url: 原始URL
            
        Returns:
            清理后的URL
        """
        try:
            parsed = urlparse(url)
            query_params = parse_qs(parsed.query)
            
            # 只保留必要的参数
            keep_params = {}
            if 'userId' in query_params:
                keep_params['userId'] = query_params['userId'][0]
            
            # 重新构建URL
            new_query = urlencode(keep_params)
            clean_url = urlunparse((
                parsed.scheme,
                parsed.netloc,
                parsed.path,
                parsed.params,
                new_query,
                parsed.fragment
            ))
            
            self.logger.info(f"URL清理: {url} -> {clean_url}")
            return clean_url
            
        except Exception as e:
            self.logger.error(f"URL清理失败: {e}")
            return url
    
    def setup_driver(self) -> webdriver.Chrome:
        """设置Chrome WebDriver"""
        chrome_options = Options()
        
        if self.headless:
            chrome_options.add_argument('--headless')
        
        # 基本设置
        chrome_options.add_argument('--no-sandbox')
        chrome_options.add_argument('--disable-dev-shm-usage')
        chrome_options.add_argument('--disable-gpu')
        chrome_options.add_argument('--window-size=1920,1080')
        
        # 反检测设置
        chrome_options.add_argument('--disable-blink-features=AutomationControlled')
        chrome_options.add_experimental_option("excludeSwitches", ["enable-automation"])
        chrome_options.add_experimental_option('useAutomationExtension', False)
        
        # 设置User-Agent
        chrome_options.add_argument('--user-agent=Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36')
        
        try:
            driver = webdriver.Chrome(options=chrome_options)
            driver.execute_script("Object.defineProperty(navigator, 'webdriver', {get: () => undefined})")
            self.logger.info("Chrome WebDriver 初始化成功")
            return driver
        except Exception as e:
            self.logger.error(f"WebDriver 初始化失败: {e}")
            raise
    
    def scroll_to_bottom(self, max_scrolls: int = 10, scroll_pause: float = 2.0) -> None:
        """
        滚动页面到底部加载更多商品
        
        Args:
            max_scrolls: 最大滚动次数
            scroll_pause: 每次滚动后的暂停时间
        """
        self.logger.info("开始滚动页面加载更多商品...")
        
        last_height = self.driver.execute_script("return document.body.scrollHeight")
        scroll_count = 0
        
        while scroll_count < max_scrolls:
            # 执行滚动到底部的JavaScript
            scroll_js = "window.scrollTo(0, document.body.scrollHeight)"
            self.driver.execute_script(scroll_js)
            
            # 等待新内容加载
            time.sleep(scroll_pause)
            
            # 检查是否有新内容加载
            new_height = self.driver.execute_script("return document.body.scrollHeight")
            
            if new_height == last_height:
                self.logger.info("已滚动到页面底部，没有更多内容")
                break
            
            last_height = new_height
            scroll_count += 1
            self.logger.info(f"完成第 {scroll_count} 次滚动，页面高度: {new_height}")
        
        self.logger.info(f"页面滚动完成，总共滚动 {scroll_count} 次")
    
    def extract_product_links(self, html_content: str) -> List[ProductInfo]:
        """
        从HTML内容中提取商品链接信息
        
        Args:
            html_content: 页面HTML内容
            
        Returns:
            商品信息列表
        """
        soup = BeautifulSoup(html_content, 'html.parser')
        products = []
        
        # 查找所有商品卡片
        product_cards = soup.find_all('div', class_='cardWarp--dZodM57A')
        
        self.logger.info(f"找到 {len(product_cards)} 个商品卡片")
        
        for card in product_cards:
            try:
                # 检查是否已售出（有mask遮罩的商品为已售出）
                mask = card.find('div', class_='maskWrap--Wvn7jvNG')
                is_sold_out = mask is not None
                
                # 如果已售出，跳过
                if is_sold_out:
                    continue
                
                # 查找商品链接
                link_element = card.find('a', class_='feeds-item-wrap--rGdH_KoF')
                if not link_element or not link_element.get('href'):
                    continue
                
                product_url = link_element.get('href')
                
                # 处理相对链接
                if product_url.startswith('//'):
                    product_url = 'https:' + product_url
                elif product_url.startswith('/'):
                    product_url = 'https://www.goofish.com' + product_url
                
                # 跳过重复链接
                if product_url in self.collected_urls:
                    continue
                
                # 提取商品标题
                title_element = link_element.find('span', class_='main-title--sMrtWSJa')
                title = title_element.get_text(strip=True) if title_element else "未知商品"
                
                # 提取价格信息
                price_container = link_element.find('div', class_='price-wrap--YzmU5cUl')
                price = ""
                if price_container:
                    sign = price_container.find('span', class_='sign--x6uVdG3X')
                    number = price_container.find('span', class_='number--NKh1vXWM')
                    decimal = price_container.find('span', class_='decimal--lSAcITCN')
                    
                    if sign and number:
                        price = sign.get_text(strip=True) + number.get_text(strip=True)
                        if decimal:
                            price += decimal.get_text(strip=True)
                
                # 提取卖家信息
                seller_element = link_element.find('p', class_='seller-text--Rr2Y3EbB')
                seller = seller_element.get_text(strip=True) if seller_element else "未知卖家"
                
                # 创建商品信息对象
                product = ProductInfo(
                    title=title,
                    url=product_url,
                    price=price,
                    seller=seller,
                    is_sold_out=is_sold_out
                )
                
                products.append(product)
                self.collected_urls.add(product_url)
                
                self.logger.debug(f"提取商品: {title} - {price} - {product_url}")
                
            except Exception as e:
                self.logger.error(f"提取商品信息时出错: {e}")
                continue
        
        self.logger.info(f"成功提取 {len(products)} 个有效商品链接")
        return products
    
    def collect_shop_products(self, shop_url: str, max_scrolls: int = 10) -> List[ProductInfo]:
        """
        采集店铺所有商品信息
        
        Args:
            shop_url: 店铺URL
            max_scrolls: 最大滚动次数
            
        Returns:
            商品信息列表
        """
        # 清理URL
        clean_shop_url = self.clean_url(shop_url)
        
        try:
            # 初始化WebDriver
            self.driver = self.setup_driver()
            
            # 访问店铺页面
            self.logger.info(f"正在访问店铺: {clean_shop_url}")
            self.driver.get(clean_shop_url)
            
            # 等待页面加载
            WebDriverWait(self.driver, 10).until(
                EC.presence_of_element_located((By.CLASS_NAME, "feeds-list-container--UkIMBPNk"))
            )
            
            # 滚动页面加载更多内容
            self.scroll_to_bottom(max_scrolls=max_scrolls)
            
            # 获取页面HTML内容
            html_content = self.driver.page_source
            
            # 提取商品链接
            products = self.extract_product_links(html_content)
            
            self.logger.info(f"采集完成! 总共获取 {len(products)} 个商品链接")
            return products
            
        except TimeoutException:
            self.logger.error("页面加载超时")
            return []
        except Exception as e:
            self.logger.error(f"采集过程中发生错误: {e}")
            return []
        finally:
            if self.driver:
                self.driver.quit()
    
    def extract_product_id(self, url: str) -> str:
        """
        从商品URL中提取商品ID
        
        Args:
            url: 商品URL
            
        Returns:
            商品ID，如果提取失败返回空字符串
        """
        try:
            match = re.search(r'id=(\d+)', url)
            if match:
                return match.group(1)
            return ""
        except Exception as e:
            self.logger.error(f"提取商品ID失败: {e}")
            return ""
    
    def generate_clean_links(self, products: List[ProductInfo]) -> List[str]:
        """
        生成清洁的商品链接列表
        
        Args:
            products: 商品信息列表
            
        Returns:
            清洁的商品链接列表
        """
        clean_links = []
        for product in products:
            product_id = self.extract_product_id(product.url)
            if product_id:
                clean_link = f"https://www.goofish.com/item?id={product_id}"
                clean_links.append(clean_link)
        
        return clean_links
    
    def save_results(self, products: List[ProductInfo], filename: str = None) -> str:
        """
        保存采集结果到JSON文件
        
        Args:
            products: 商品信息列表
            filename: 输出文件名
            
        Returns:
            保存的文件路径
        """
        if filename is None:
            timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
            filename = f"goofish_products_{timestamp}.json"
        
        # 转换为字典格式
        products_data = {
            'collected_at': datetime.now().isoformat(),
            'total_count': len(products),
            'products': [product.to_dict() for product in products]
        }
        
        # 保存到文件
        try:
            with open(filename, 'w', encoding='utf-8') as f:
                json.dump(products_data, f, ensure_ascii=False, indent=2)
            
            self.logger.info(f"结果已保存到: {filename}")
            return filename
            
        except Exception as e:
            self.logger.error(f"保存文件失败: {e}")
            raise


def main():
    """主函数 - 示例用法"""
    # 示例店铺URL
    shop_url = "https://www.goofish.com/personal?spm=a21ybx.item.itemHeader.1.5e723da6B88pVm&userId=133100664"
    
    # 创建采集器实例
    collector = GoofishCollector(headless=False, wait_time=3)
    
    print("="*60)
    print("咸鱼店铺商品链接采集器")
    print("="*60)
    
    # 开始采集
    products = collector.collect_shop_products(shop_url, max_scrolls=15)
    
    if products:
        # 保存结果
        output_file = collector.save_results(products)
        
        # 显示采集结果摘要
        print(f"\n采集完成! 详细信息:")
        print(f"- 总商品数量: {len(products)}")
        print(f"- 已售出商品: 已自动过滤")
        print(f"- 重复商品: 已自动去重")
        print(f"- 结果文件: {output_file}")
        
        # 显示前5个商品信息
        print(f"\n前5个商品预览:")
        for i, product in enumerate(products[:5], 1):
            print(f"{i}. {product.title}")
            print(f"   价格: {product.price}")
            print(f"   链接: {product.url}")
            print(f"   卖家: {product.seller}")
            print()
    else:
        print("采集失败，未获取到任何商品信息")


if __name__ == "__main__":
    main()
