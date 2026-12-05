import streamlit as st
import pandas as pd
import os
import glob

st.set_page_config(
    page_title="Olist E-commerce Analytics",
    page_icon="🛒",
    layout="wide"
)


# Questions
question_dict={
    'Choose one':None,
    'monthly_revenue':'monthly_revenue.csv',
    'top_categories':'top_categories.csv',
    'top_customers':'top_customers.csv',
    'late_deliveries_effect':'late_deliveries_effect.csv',
    'repeat_purchase_rate':'repeat_purchase_rate.csv',
    'time_between_first_second':'time_between_first_second.csv',
    'avg_delivery_time':'avg_delivery_time.csv',
    'payment_order_value':'payment_order_value.csv'
    }


# data loading
folder_name='olist_findings'

def load_data(file_name):
    return pd.read_csv(os.path.join(folder_name,file_name))




#image Loading
def load_img(file_name):
    img_folder='image'
    folder = os.path.join(img_folder, file_name)
    if not os.path.exists(folder):
        st.error(f"Folder not found: {folder}")
        return

    images = glob.glob(os.path.join(folder, '*.png'))
    if not images:
        st.warning(f"No PNG images found in {folder}")
        return

    obs = observations.get(question, [])
    for i, img in enumerate(images):
        st.image(img, width='stretch')
        st.subheader("Observation:")
        if i < len(obs):
            st.markdown(f"- {obs[i]}")
        else:
            st.info("No observation available.")

        st.markdown("<br><br>", unsafe_allow_html=True)



# Observations
observations = {
    'monthly_revenue': [
        "Revenue peaked at 977,544.69 in May 2018, but declined afterward, reaching 838,576.64 in August 2018, indicating a slowdown in revenue momentum.",
        "Revenue increased significantly throughout 2017, reaching its highest point in November 2017 at 987,765.37, with a remarkable 52.4% month-over-month growth",
    ],
    'avg_delivery_time':[
        "SP (São Paulo) generates the highest revenue (5.07M) and has one of the fastest average delivery times (9 days), making it the key market.",
        "AL (Alagoas), AM (Amazonas) and AP (Amapá) have the longest average delivery times (25-27 days), pointing to possible logistics challenges in these regions.",
        "Revenue is heavily concentrated in a few states, led by SP and RJ, so these markets matter most for focus and logistics investment.",
    ],
    'top_categories':[
        "The health_beauty category generates the highest revenue (1.26M), followed by watches_gifts (1.21M) and bed_bath_table (1.04M). Together, the top 10 categories contribute 63.22% of total revenue, showing that a relatively small group of categories drives the majority of sales.",
        "The top 17 out of 71 categories (approximately 24%) contribute 80.72% of total revenue, closely following the 80/20 Pareto principle. This indicates that revenue is highly concentrated in a limited number of categories, while the remaining categories collectively contribute a smaller share."
    ],
    'top_customers':[
        "The top 30% of customers (first 3 deciles) contribute 67.68% of total revenue, while the top 50% contribute approximately 83.31%. This highlights a strong concentration of revenue among a relatively small group of customers.",
        "The top 10% of customers generate 41.1% of total revenue, contributing approximately 5.43M. Revenue then declines consistently across subsequent deciles, with the bottom 10% contributing only 1.32%, indicating that high-value customers play a major role in overall revenue generation."
    ],
    'time_between_first_second':[
        "Same-day is the largest group, with 897 customers (about 30% of the 2,997 repeat customers). These may be split orders rather than true repeat purchases, so they should be read with caution.",
        "Excluding same-day orders, 636 customers (about 21%) made their second purchase within 1-30 days, while 938 customers (about 31%) took more than 90 days. Repeat timing varies widely across customers.",
    ],
    'repeat_purchase_rate':[
        "Only 3.12% of customers made repeat purchases, while the remaining 96.88% purchased only once, indicating a very low repeat purchase rate and potential opportunities to improve customer retention.",
        "Out of 96,096 customers, 93,099 were non-repeating customers, compared to just 2,997 repeat customers. This means non-repeat customers outnumber repeat customers by approximately 31:1, highlighting a strong dependence on one-time buyers."
    ],
    'late_deliveries_effect':[
        "Orders delivered on time received an average review score of 4.29, compared to just 2.27 for late deliveries. This significant difference of 2.02 points highlights the strong relationship between timely delivery and customer satisfaction.",
        "Out of 96,361 orders, 93.35% (89,952) were delivered on time, while only 6.65% (6,409) experienced late delivery. Although most orders were delivered on time, late deliveries had a noticeably negative impact on customer reviews."
    ],
    'payment_order_value':[
        "Average payment value generally increases with the number of credit card installments. Customers paying in 10 installments have the highest total payment value (2.21M) and an average payment value of 416.10, while 1-installment payments average 96.05. This suggests that higher-value purchases are more likely to be split into multiple installments.",
        "The heatmap highlights that credit card payments dominate across installment options, with the strongest order concentration at 1, 2, 3, 4, 5, and 10 installments. The 10-installment option stands out with 5,315 orders and the highest average payment value among the major installment groups.",
        "Credit cards are the dominant payment method, supporting both installment-based and single-payment purchases. Boleto is another significant payment method, while debit cards and vouchers contribute comparatively smaller payment values.",
        "Credit cards account for the highest number of orders, with approximately 69,000 orders across installment options, followed by boleto (19,784), voucher (3,866), and debit card (1,528). This indicates a strong customer preference for credit card payments."
    ]
}






# creating sidebar
with st.sidebar:
    st.header("Analysis")
    question = st.selectbox(
        "Choose the analysis",
        list(question_dict.keys())
    )




# displaying
if(question=='Choose one'):
    st.info("Select an analysis from the sidebar")

else:
    file_name=question_dict[question]
    table=load_data(file_name)
    st.header(question)
    load_img(question)
    st.markdown("<br><br>", unsafe_allow_html=True)
    with st.expander("view data"):
        st.dataframe(table,width='stretch')
        