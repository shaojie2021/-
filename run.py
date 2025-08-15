#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
咸鱼商品采集器运行脚本
简化版的使用接口
"""

import os
import sys
from datetime import datetime
from goofish_collector import GoofishCollector
from config import COLLECTOR_CONFIG


def ensure_output_dir():
    """确保输出目录存在"""
    output_dir = COLLECTOR_CONFIG['output_dir']
    if not os.path.exists(output_dir):
        os.makedirs(output_dir)
        print(f"创建输出目录: {output_dir}")


def main():
    """主运行函数"""
    print("="*60)
    print("咸鱼店铺商品链接采集器")
    print("="*60)
    
    # 获取用户输入的店铺URL
    if len(sys.argv) > 1:
        shop_url = sys.argv[1]
    else:
        print("请输入咸鱼店铺链接:")
        print("格式示例: https://www.goofish.com/personal?spm=a21ybx.item.itemHeader.1.5e723da6B88pVm&userId=133100664")
        shop_url = input("店铺URL: ").strip()
    
    if not shop_url:
        print("错误: 请提供有效的店铺URL")
        return
    
    # 验证URL格式
    if 'goofish.com' not in shop_url or 'userId' not in shop_url:
        print("错误: 请提供有效的咸鱼店铺链接")
        return
    
    # 确保输出目录存在
    ensure_output_dir()
    
    # 创建采集器
    collector = GoofishCollector(
        headless=COLLECTOR_CONFIG['headless'],
        wait_time=COLLECTOR_CONFIG['wait_time']
    )
    
    print(f"\n开始采集店铺: {shop_url}")
    print("-" * 60)
    
    try:
        # 开始采集
        products = collector.collect_shop_products(
            shop_url, 
            max_scrolls=COLLECTOR_CONFIG['max_scrolls']
        )
        
        if products:
            # 生成清洁的商品链接
            clean_links = collector.generate_clean_links(products)
            
            # 只输出链接
            print(f"\n采集到的商品链接: 总共获取 {len(clean_links)} 个商品链接")
            print("-" * 60)
            for link in clean_links:
                print(link)
                
        else:
            print("\n采集失败或没有找到任何商品")
            print("可能的原因:")
            print("1. 网络连接问题")
            print("2. 店铺链接无效")
            print("3. 页面结构发生变化")
            print("4. 被网站反爬虫检测")
            
    except KeyboardInterrupt:
        print("\n用户中断了采集过程")
    except Exception as e:
        print(f"\n采集过程中发生错误: {e}")
        print("请检查网络连接和Chrome浏览器是否正确安装")


if __name__ == "__main__":
    main()
