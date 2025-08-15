#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
配置文件
"""

# 采集器设置
COLLECTOR_CONFIG = {
    # 浏览器设置
    'headless': True,   # Docker环境下默认使用无头模式
    'wait_time': 3,     # 页面加载等待时间(秒)
    'timeout': 10,      # 页面加载超时时间(秒)
    
    # 滚动设置
    'max_scrolls': 15,      # 最大滚动次数
    'scroll_pause': 2.0,    # 每次滚动后的暂停时间(秒)
    
    # 输出设置
    'output_dir': 'output',     # 输出目录
    'log_file': 'goofish_collector.log',  # 日志文件
    
    # User-Agent
    'user_agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36'
}

# 目标选择器配置
SELECTORS = {
    'product_container': '.feeds-list-container--UkIMBPNk',
    'product_card': '.cardWarp--dZodM57A',
    'product_link': '.feeds-item-wrap--rGdH_KoF',
    'sold_out_mask': '.maskWrap--Wvn7jvNG',
    'product_title': '.main-title--sMrtWSJa',
    'price_container': '.price-wrap--YzmU5cUl',
    'price_sign': '.sign--x6uVdG3X',
    'price_number': '.number--NKh1vXWM',
    'price_decimal': '.decimal--lSAcITCN',
    'seller_name': '.seller-text--Rr2Y3EbB'
}

# URL处理配置
URL_CONFIG = {
    'base_domain': 'https://www.goofish.com',
    'keep_params': ['userId'],  # 需要保留的URL参数
}
