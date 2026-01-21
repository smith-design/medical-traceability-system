<template>
  <div class="dashboard-container">
    <!-- 顶部欢迎区域 -->
    <div class="welcome-section">
      <div class="welcome-content">
        <h1>医疗产品溯源防伪系统</h1>
        <p>保障医疗产品安全，守护人民健康</p>
      </div>
    </div>

    <!-- 数据统计卡片 -->
    <el-row :gutter="20" class="stats-row">
      <el-col :xs="24" :sm="12" :md="6">
        <div class="stat-card" style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);">
          <div class="stat-icon">
            <i class="el-icon-box"></i>
          </div>
          <div class="stat-info">
            <div class="stat-value">{{ stats.productCount }}</div>
            <div class="stat-label">产品总数</div>
          </div>
        </div>
      </el-col>
      <el-col :xs="24" :sm="12" :md="6">
        <div class="stat-card" style="background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);">
          <div class="stat-icon">
            <i class="el-icon-document"></i>
          </div>
          <div class="stat-info">
            <div class="stat-value">{{ stats.batchCount }}</div>
            <div class="stat-label">生产批次</div>
          </div>
        </div>
      </el-col>
      <el-col :xs="24" :sm="12" :md="6">
        <div class="stat-card" style="background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);">
          <div class="stat-icon">
            <i class="el-icon-postcard"></i>
          </div>
          <div class="stat-info">
            <div class="stat-value">{{ stats.codeCount }}</div>
            <div class="stat-label">溯源码数量</div>
          </div>
        </div>
      </el-col>
      <el-col :xs="24" :sm="12" :md="6">
        <div class="stat-card" style="background: linear-gradient(135deg, #43e97b 0%, #38f9d7 100%);">
          <div class="stat-icon">
            <i class="el-icon-view"></i>
          </div>
          <div class="stat-info">
            <div class="stat-value">{{ stats.scanCount }}</div>
            <div class="stat-label">扫码查询次数</div>
          </div>
        </div>
      </el-col>
    </el-row>

    <!-- 功能模块区域 -->
    <el-row :gutter="20" class="feature-row">
      <el-col :xs="24" :md="16">
        <el-card class="feature-card">
          <div slot="header" class="card-header">
            <span><i class="el-icon-s-grid"></i> 核心功能</span>
          </div>
          <el-row :gutter="20">
            <el-col :xs="12" :sm="8" :md="6" v-for="item in features" :key="item.name">
              <div class="feature-item" @click="navigateTo(item.path)">
                <div class="feature-icon" :style="{ background: item.color }">
                  <i :class="item.icon"></i>
                </div>
                <div class="feature-name">{{ item.name }}</div>
              </div>
            </el-col>
          </el-row>
        </el-card>
      </el-col>
      <el-col :xs="24" :md="8">
        <el-card class="feature-card">
          <div slot="header" class="card-header">
            <span><i class="el-icon-warning-outline"></i> 系统公告</span>
          </div>
          <div class="notice-list">
            <div class="notice-item" v-for="(notice, index) in notices" :key="index">
              <el-tag :type="notice.type" size="mini">{{ notice.tag }}</el-tag>
              <span class="notice-title">{{ notice.title }}</span>
              <span class="notice-time">{{ notice.time }}</span>
            </div>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <!-- 溯源流程说明 -->
    <el-card class="process-card">
      <div slot="header" class="card-header">
        <span><i class="el-icon-s-operation"></i> 医疗产品溯源流程</span>
      </div>
      <div class="process-steps">
        <div class="process-step">
          <div class="step-icon" style="background: #409EFF;">
            <i class="el-icon-office-building"></i>
          </div>
          <div class="step-title">生产厂商</div>
          <div class="step-desc">产品生产、质检、入库</div>
        </div>
        <div class="process-arrow">
          <i class="el-icon-right"></i>
        </div>
        <div class="process-step">
          <div class="step-icon" style="background: #67C23A;">
            <i class="el-icon-postcard"></i>
          </div>
          <div class="step-title">赋码管理</div>
          <div class="step-desc">生成唯一溯源防伪码</div>
        </div>
        <div class="process-arrow">
          <i class="el-icon-right"></i>
        </div>
        <div class="process-step">
          <div class="step-icon" style="background: #E6A23C;">
            <i class="el-icon-truck"></i>
          </div>
          <div class="step-title">流通环节</div>
          <div class="step-desc">物流、经销商、医院</div>
        </div>
        <div class="process-arrow">
          <i class="el-icon-right"></i>
        </div>
        <div class="process-step">
          <div class="step-icon" style="background: #F56C6C;">
            <i class="el-icon-mobile-phone"></i>
          </div>
          <div class="step-title">扫码验真</div>
          <div class="step-desc">消费者扫码查询真伪</div>
        </div>
        <div class="process-arrow">
          <i class="el-icon-right"></i>
        </div>
        <div class="process-step">
          <div class="step-icon" style="background: #909399;">
            <i class="el-icon-data-analysis"></i>
          </div>
          <div class="step-title">数据分析</div>
          <div class="step-desc">溯源数据统计分析</div>
        </div>
      </div>
    </el-card>

    <!-- 底部信息 -->
    <div class="footer-info">
      <p>医疗产品溯源防伪系统 - 保障医疗安全，守护生命健康</p>
      <p>符合《药品管理法》《医疗器械监督管理条例》等法规要求</p>
    </div>
  </div>
</template>

<script>
import { getDashboardStats } from "@/api/ewem/statistics";

export default {
  name: "Index",
  data() {
    return {
      stats: {
        productCount: 0,
        batchCount: 0,
        codeCount: 0,
        scanCount: 0
      },
      features: [
        { name: "产品管理", icon: "el-icon-box", color: "#409EFF", path: "/basicData/product" },
        { name: "产品分类", icon: "el-icon-folder", color: "#67C23A", path: "/basicData/category" },
        { name: "批次管理", icon: "el-icon-document", color: "#E6A23C", path: "/basicData/batch" },
        { name: "码管理", icon: "el-icon-postcard", color: "#F56C6C", path: "/code/code" },
        { name: "环节模板", icon: "el-icon-connection", color: "#909399", path: "/link/link" },
        { name: "扫码记录", icon: "el-icon-view", color: "#9B59B6", path: "/code/scanLog" },
        { name: "码申请", icon: "el-icon-edit-outline", color: "#3498DB", path: "/code/apply" },
        { name: "系统监控", icon: "el-icon-s-data", color: "#1ABC9C", path: "/monitor/server" }
      ],
      notices: [
        { tag: "重要", type: "danger", title: "医疗产品溯源防伪系统上线", time: "2024-01-15" },
        { tag: "通知", type: "warning", title: "新增批次追溯功能", time: "2024-01-10" },
        { tag: "公告", type: "info", title: "溯源码生成规则更新", time: "2024-01-05" },
        { tag: "提示", type: "success", title: "移动端扫码功能优化", time: "2024-01-01" }
      ]
    };
  },
  created() {
    this.loadStats();
  },
  methods: {
    loadStats() {
      getDashboardStats().then(response => {
        if (response.data) {
          this.stats = response.data;
        }
      }).catch(() => {
        // 如果API失败，使用默认数据
        console.log("统计数据加载失败，使用默认数据");
      });
    },
    navigateTo(path) {
      this.$router.push(path);
    }
  }
};
</script>

<style scoped lang="scss">
.dashboard-container {
  padding: 20px;
  background: #f5f7fa;
  min-height: calc(100vh - 84px);
}

.welcome-section {
  background: linear-gradient(135deg, #1e3c72 0%, #2a5298 100%);
  border-radius: 12px;
  padding: 40px;
  margin-bottom: 20px;
  color: white;
  text-align: center;
  
  h1 {
    font-size: 32px;
    margin-bottom: 10px;
    font-weight: 600;
  }
  
  p {
    font-size: 16px;
    opacity: 0.9;
  }
}

.stats-row {
  margin-bottom: 20px;
}

.stat-card {
  border-radius: 12px;
  padding: 25px;
  color: white;
  display: flex;
  align-items: center;
  margin-bottom: 20px;
  box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
  transition: transform 0.3s;
  
  &:hover {
    transform: translateY(-5px);
  }
  
  .stat-icon {
    font-size: 40px;
    margin-right: 20px;
    opacity: 0.9;
  }
  
  .stat-info {
    .stat-value {
      font-size: 28px;
      font-weight: bold;
    }
    
    .stat-label {
      font-size: 14px;
      opacity: 0.9;
    }
  }
}

.feature-row {
  margin-bottom: 20px;
}

.feature-card {
  border-radius: 12px;
  margin-bottom: 20px;
  
  .card-header {
    font-size: 16px;
    font-weight: 600;
    
    i {
      margin-right: 8px;
      color: #409EFF;
    }
  }
}

.feature-item {
  text-align: center;
  padding: 20px 10px;
  cursor: pointer;
  border-radius: 8px;
  transition: all 0.3s;
  
  &:hover {
    background: #f5f7fa;
    transform: translateY(-3px);
  }
  
  .feature-icon {
    width: 50px;
    height: 50px;
    border-radius: 12px;
    display: flex;
    align-items: center;
    justify-content: center;
    margin: 0 auto 10px;
    
    i {
      font-size: 24px;
      color: white;
    }
  }
  
  .feature-name {
    font-size: 14px;
    color: #333;
  }
}

.notice-list {
  .notice-item {
    padding: 12px 0;
    border-bottom: 1px solid #eee;
    display: flex;
    align-items: center;
    
    &:last-child {
      border-bottom: none;
    }
    
    .el-tag {
      margin-right: 10px;
    }
    
    .notice-title {
      flex: 1;
      font-size: 14px;
      color: #333;
      overflow: hidden;
      text-overflow: ellipsis;
      white-space: nowrap;
    }
    
    .notice-time {
      font-size: 12px;
      color: #999;
    }
  }
}

.process-card {
  border-radius: 12px;
  margin-bottom: 20px;
  
  .card-header {
    font-size: 16px;
    font-weight: 600;
    
    i {
      margin-right: 8px;
      color: #409EFF;
    }
  }
}

.process-steps {
  display: flex;
  align-items: center;
  justify-content: center;
  flex-wrap: wrap;
  padding: 20px 0;
}

.process-step {
  text-align: center;
  padding: 10px 20px;
  
  .step-icon {
    width: 60px;
    height: 60px;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    margin: 0 auto 10px;
    
    i {
      font-size: 28px;
      color: white;
    }
  }
  
  .step-title {
    font-size: 16px;
    font-weight: 600;
    color: #333;
    margin-bottom: 5px;
  }
  
  .step-desc {
    font-size: 12px;
    color: #999;
  }
}

.process-arrow {
  font-size: 24px;
  color: #ddd;
  padding: 0 10px;
}

.footer-info {
  text-align: center;
  padding: 30px 0;
  color: #999;
  
  p {
    margin: 5px 0;
    font-size: 14px;
  }
}

@media (max-width: 768px) {
  .welcome-section h1 {
    font-size: 24px;
  }
  
  .process-arrow {
    display: none;
  }
  
  .process-step {
    width: 50%;
    margin-bottom: 20px;
  }
}
</style>
