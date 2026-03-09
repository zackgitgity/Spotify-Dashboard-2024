Spotify Streaming Analytics Dashboard
Overview

This project builds an end-to-end data analytics pipeline and interactive dashboard to explore patterns in Spotify music streaming. The workflow includes data cleaning, warehouse modeling, and business intelligence visualization.

Using a dataset of Spotify tracks and platform engagement metrics, the dashboard analyzes streaming trends, artist performance, and release patterns to uncover insights about how music performs in the streaming era.

The final output is an interactive Power BI dashboard that allows users to explore streaming metrics across artists, tracks, and time.

Dashboard Preview

The dashboard includes multiple interactive pages:

Home – Streaming Overview

Provides a high-level summary of streaming performance.

Insights include:

Total Spotify streams

Total YouTube views

Total TikTok views

Number of tracks analyzed

Top streamed songs

Users can filter results by:

Artist

Year

Explicit vs clean tracks

Track search

Track Performance Analysis

Analyzes how individual tracks perform across streaming platforms.

Visualizations include:

Scatter chart: Spotify popularity vs total streams

Platform comparison (Spotify, YouTube, TikTok)

Track-level performance table

This helps identify:

Viral songs

Popular tracks with lower streaming volume

Platform-specific engagement differences

Release Trends

Explores how music release patterns have changed over time.

Key insights:

Number of tracks released per year

Average streams per track by release year

Relationship between release volume and streaming performance

These charts reveal how the growth of music releases affects streaming performance per track.

Data Pipeline

The project follows a structured analytics workflow:

Raw Dataset
     ↓
Data Cleaning
     ↓
PostgreSQL Data Warehouse
     ↓
Star Schema Modeling
     ↓
Power BI Dashboard
Data Warehouse Design

A star schema was implemented in PostgreSQL to support efficient analytics.

Fact Table
fact_track_metrics

Contains engagement metrics such as:

Spotify streams

Spotify popularity

YouTube views

TikTok likes

TikTok views

playlist reach metrics

Dimension Tables
dim_track
dim_artist
dim_album
dim_date

These provide descriptive context for analysis.

Example relationships:

fact_track_metrics
        │
        │
     dim_track
      │     │
dim_artist  dim_album
                │
             dim_date
Tools Used

PostgreSQL – Data warehouse and star schema modeling

Power BI – Data visualization and dashboard creation

SQL – Data transformation and schema design

DAX – Measures and aggregations in Power BI

Key Insights

Some insights uncovered in the analysis include:

Streaming performance is highly concentrated among a small number of artists.

Songs with high popularity scores tend to correlate with higher streaming volumes.

The number of song releases has increased significantly in recent years.

As release volume increases, average streams per track may decline, suggesting market saturation.

Example Metrics Used

Examples of DAX measures used in the dashboard:

Total Spotify Streams = SUM(fact_track_metrics[spotify_streams])

Track Count = DISTINCTCOUNT(dim_track[track_id])

Avg Streams per Track =
DIVIDE([Total Spotify Streams], [Track Count])
Repository Structure
spotify-analytics-dashboard
│
├── data
│   └── Spotify.csv
│
├── sql
│   ├── schema.sql
│   ├── transformations.sql
│
├── dashboard
│   └── Spotify Dashboard.pbix
│
└── README.md
Future Improvements

Possible extensions for this project include:

Automated data ingestion pipeline

Real-time market tracking using Spotify APIs

Integration with financial market data for music industry analysis

Additional dashboards for artist growth and playlist impact

Author

Built as a data analytics and data engineering portfolio project demonstrating:

data modeling

SQL analytics

BI dashboard design

data storytelling
