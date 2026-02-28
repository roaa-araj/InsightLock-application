"""
Machine Learning Classification Script for Teen Phone Addiction Dataset
This script trains and evaluates multiple classification models.
"""
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.model_selection import train_test_split, cross_val_score, RandomizedSearchCV, RepeatedStratifiedKFold
from sklearn.svm import SVC
from sklearn.tree import DecisionTreeClassifier
from sklearn.ensemble import RandomForestClassifier
from xgboost import XGBClassifier
from sklearn.metrics import (
    accuracy_score, precision_score, recall_score, f1_score,
    confusion_matrix, classification_report, roc_auc_score, roc_curve
)
from sklearn.preprocessing import StandardScaler
from sklearn.preprocessing import label_binarize
import joblib
import os
import warnings
warnings.filterwarnings('ignore')

# Set style for visualizations
sns.set_style("whitegrid")
plt.rcParams['figure.figsize'] = (12, 8)

class MLClassifier:
    """
    A class to handle machine learning classification tasks.
    """
    
    def __init__(self, data_path, output_dir='ml_results'):
        """
        Initialize the classifier.
        
        Parameters:
        -----------
        data_path : str
            Path to the preprocessed CSV file
        output_dir : str
            Directory to save model results and visualizations
        """
        self.data_path = data_path
        self.output_dir = output_dir
        self.data = None
        self.X_train = None
        self.X_test = None
        self.y_train = None
        self.y_test = None
        self.models = {}
        self.results = {}
        self.best_models = {}
        self.class_names = {0: 'Low', 1: 'Medium', 2: 'High'}  # Default class names
        self.present_classes = None  # Will be set during data preparation
        self.feature_names = None
        
        # Create output directory if it doesn't exist
        if not os.path.exists(output_dir):
            os.makedirs(output_dir)
        
        # Create subdirectories for different types of outputs
        for subdir in ['confusion_matrices', 'roc_curves', 'feature_importance', 'models']:
            path = os.path.join(output_dir, subdir)
            if not os.path.exists(path):
                os.makedirs(path)
    
    def load_data(self):
        """Load the preprocessed dataset."""
        print("="*80)
        print("LOADING PREPROCESSED DATA")
        print("="*80)
        
        self.data = pd.read_csv(self.data_path)
        print(f"Data loaded successfully! Shape: {self.data.shape}")
        print(f"Columns: {list(self.data.columns)}")
        
        return self
    
    def prepare_data(self, test_size=0.2, random_state=42):
        """
        Prepare data for training and testing.
        
        Parameters:
        -----------
        test_size : float
            Proportion of data to use for testing
        random_state : int
            Random seed for reproducibility
        """
        print("\n" + "="*80)
        print("PREPARING DATA FOR TRAINING")
        print("="*80)
        
        # Bin the addiction levels into classes
        levels = self.data['Addiction_Level']
        low_th = 8.7
        med_th = 10.0
        max_val = levels.max()
        if med_th >= max_val:
            med_th = max_val - 0.01  # Ensure space for the top bin
        bin_edges = [levels.min() - 0.01, low_th, med_th, max_val + 1e-6]
        labels = [0, 1, 2]
        self.data['Addiction_Class'] = pd.cut(
            levels,
            bins=bin_edges,
            labels=labels,
            include_lowest=True
        )
        
        # Visualize the distribution
        fig, axes = plt.subplots(1, 2, figsize=(14, 5))
        # Histogram of Addiction_Level
        axes[0].hist(levels, bins=30, color='steelblue', edgecolor='black', alpha=0.7)
        axes[0].axvline(low_th, color='orange', linestyle='--', label='Low/Medium Threshold')
        axes[0].axvline(med_th, color='red', linestyle='--', label='Medium/High Threshold')
        axes[0].set_title('Distribution of Addiction Level')
        axes[0].set_xlabel('Addiction Level')
        axes[0].set_ylabel('Frequency')
        axes[0].legend()
        # Bar plot of Addiction_Class counts
        class_counts = self.data['Addiction_Class'].value_counts().sort_index()
        class_labels = ['Low (0)', 'Medium (1)', 'High (2)']
        axes[1].bar(class_labels, class_counts.values, color=['green', 'orange', 'red'], edgecolor='black')
        axes[1].set_title('Addiction Class Counts')
        axes[1].set_xlabel('Addiction Class')
        axes[1].set_ylabel('Count')
        for i, v in enumerate(class_counts.values):
            axes[1].text(i, v + 1, str(v), ha='center', va='bottom', fontweight='bold')
        plt.tight_layout()
        plot_path = os.path.join(self.output_dir, 'addiction_distribution.png')
        plt.savefig(plot_path, dpi=300, bbox_inches='tight')
        plt.close()
        print(f"Distribution plot saved to: {plot_path}")
        
        # Separate features and target
        X = self.data.drop(['Addiction_Level', 'Addiction_Class'], axis=1)
        y = self.data['Addiction_Class']
        self.feature_names = X.columns.tolist()
        
        # Print class distribution for reference
        print(f"\nFeatures shape: {X.shape}")
        print(f"Target shape: {y.shape}")
        print(f"\nClass distribution:")
        print(y.value_counts().sort_index())
        
        print((self.data['Addiction_Level'] <= 8.7).sum())  # class 0
        print(((self.data['Addiction_Level'] > 8.7) & (self.data['Addiction_Level'] <= 10)).sum())  # class 1
        print((self.data['Addiction_Level'] > 10).sum())  # class 2
        print("Unique Addiction_Level values:", self.data['Addiction_Level'].nunique())
        
        # Split data
        self.X_train, self.X_test, self.y_train, self.y_test = train_test_split(
            X, y, test_size=test_size, random_state=random_state, stratify=y
        )
        
        # Scale the features
        scaler = StandardScaler()
        self.X_train = scaler.fit_transform(self.X_train)
        self.X_test = scaler.transform(self.X_test)
        self.scaler = scaler
        
        print(f"\nTraining set size: {len(self.X_train)}")
        print(f"Test set size: {len(self.X_test)}")
        print(f"\nTraining set class distribution:")
        print(self.y_train.value_counts().sort_index())
        print(f"\nTest set class distribution:")
        print(self.y_test.value_counts().sort_index())
        
        # Determine present classes for dynamic labeling
        self.present_classes = sorted(y.unique())
        print(f"\nPresent classes: {self.present_classes}")
        
        return self
    
    def initialize_models(self):
        """Initialize all classification models."""
        print("\n" + "="*80)
        print("INITIALIZING MODELS")
        print("="*80)
        
        # Define models with initial parameters
        self.models = {
            'SVM': SVC(
                kernel='rbf', C=0.8, probability=True, random_state=42, class_weight='balanced'
            ),
            'Decision Tree': DecisionTreeClassifier(random_state=42, class_weight='balanced'),
            'Random Forest': RandomForestClassifier(random_state=42, n_jobs=-1, class_weight='balanced'),
            'XGBoost': XGBClassifier(
                random_state=42,
                eval_metric='mlogloss',
                n_estimators=200,
                max_depth=4,
                learning_rate=0.05,
                subsample=0.8,
                colsample_bytree=0.8,
                reg_alpha=1.0,
                reg_lambda=10.0,
                n_jobs=-1
            ),
        }
        
        print("Initialized models:")
        for name in self.models.keys():
            print(f" - {name}")
        
        return self
    
    def perform_hyperparameter_tuning(self):
        """Perform hyperparameter tuning using RandomizedSearchCV."""
        print("\n" + "="*80)
        print("HYPERPARAMETER TUNING")
        print("="*80)
        
        param_grids = {
            'SVM': {
                'C': [0.005, 0.01, 0.05, 0.5, 0.1],
                'gamma': ['scale', 0.1, 0.3, 0.5],
                'kernel': ['rbf', 'poly', 'sigmoid'], # linear -> overfitting
                'class_weight': ['balanced']
            },
            'Decision Tree': {
                'max_depth': [3, 4, 5, 6],
                'min_samples_split': [20, 40, 80],
                'min_samples_leaf': [20, 40, 60],
                'max_leaf_nodes': [20, 40, 80, None],
                'ccp_alpha': [0.0, 0.001, 0.005, 0.01],
                'class_weight': ['balanced']
            },
              # 'Random Forest': {
            #     'n_estimators': [100, 150],
            #     'max_depth': [6, 8, 10],
            #     'min_samples_leaf': [10, 20],
            #     'max_features': ['sqrt'],
            #     'class_weight': ['balanced']
            # },
            'Random Forest': {
                'n_estimators': [300, 500, 800],
                'max_depth': [5, 7, 9, 12, None],
                'min_samples_split': [15, 30, 50, 100],
                'min_samples_leaf': [20, 40, 60, 100],
                'max_features': ['sqrt', 'log2', 0.25, 0.4],
                'class_weight': ['balanced', 'balanced_subsample'],
                'max_samples': [0.6, 0.75, 0.9],
                'ccp_alpha': [0.0, 0.001, 0.005]
            },
            'XGBoost': {
                'n_estimators': [300, 500, 800],
                'max_depth': [3, 4, 5, 6],
                'learning_rate': [0.005, 0.008, 0.01, 0.015],
                'subsample': [0.55, 0.65, 0.75, 0.85],
                'colsample_bytree': [0.5, 0.6, 0.7, 0.8],
                'reg_lambda': [10, 30, 60, 100],
                'reg_alpha': [1, 5, 15, 30],
                'min_child_weight': [5, 10, 20, 40],
                'gamma': [0.2, 0.5, 1.0, 2.0],
                'scale_pos_weight': [1, 1.5, 2.0],
                'objective': ['multi:softprob'],
                'eval_metric': ['mlogloss', 'auc', 'aucpr']
            }
             # 'XGBoost': {
            #     'n_estimators': [100, 150],
            #     'max_depth': [3, 4],
            #     'learning_rate': [0.01, 0.03],
            #     'subsample': [0.7, 0.8],
            #     'colsample_bytree': [0.7, 0.8],
            #     'reg_lambda': [5, 10, 20],
            #     'reg_alpha': [0.1, 1.0]
            # },

            # 'ANN': {
            #     'hidden_layer_sizes': [(50,), (100,), (50, 30)],
            #     'alpha': [0.001, 0.01, 0.1],           # L2 regularization قوي
            #     'learning_rate_init': [0.001, 0.005, 0.01],
            #     'activation': ['relu'],
            #     'solver': ['adam']
            # }
            # ===================================================================================
        }
        # Old 
        # param_grids = {
        #         'SVM': { #svm lower overfitting 
        #             'C': [0.01, 0.05, 0.1, 0.3, 0.5],          
        #             'gamma': ['scale', 0.03, 0.1, 0.3, 1.0],  
        #             'kernel': ['rbf'],               
        #             'class_weight': ['balanced', None]        
        #         },

        #         'Decision Tree': {
        #             'max_depth': [3, 5, 7, 9],                
        #             'min_samples_split': [10, 20, 40, 60],    
        #             'min_samples_leaf': [10, 20, 30, 50],    
        #             'criterion': ['gini', 'entropy'],
        #             'class_weight': ['balanced', None]
        #         },
        #         'Random Forest': {
        #                     'n_estimators': [100, 200, 300],
        #                     'max_depth': [10, 15, None],
        #                     'min_samples_split': [2, 5],
        #                     'min_samples_leaf': [1, 2],
        #                     'max_features': ['sqrt', 'log2']
        #                 },
        #         'XGBoost': {
        #             'n_estimators': [100, 200, 300],
        #             'max_depth': [3, 5, 7],
        #             'learning_rate': [0.01, 0.1, 0.3],
        #             'subsample': [0.8, 1.0],
        #             'colsample_bytree': [0.8, 1.0]
        #         }           
                
        #         }
        # Define parameter grids for each model2
        # param_grids = {
        #     'SVM': {
        #         'C': [0.01, 0.1, 0.5, 1.0, 2.0],         
        #         'gamma': ['scale', 0.01, 0.03, 0.1, 0.3],
        #         'kernel': ['rbf'],            
        #         'class_weight': ['balanced', None]        
        #     },

        #     'Decision Tree': {
        #         'max_depth': [4, 6, 8, 10],              
        #         'min_samples_split': [5, 10, 20],         
        #         'min_samples_leaf': [4, 8, 12, 20],       
        #         'criterion': ['gini', 'entropy'],
        #         'class_weight': ['balanced', None]        
        #     },

          
        #     'Random Forest': {
        #         'n_estimators': [100, 200, 300],
        #         'max_depth': [10, 15, None],
        #         'min_samples_split': [2, 5],
        #         'min_samples_leaf': [1, 2],
        #         'max_features': ['sqrt', 'log2'],
        #         'class_weight': ['balanced', 'balanced_subsample', None]
        #     },

        #      'XGBoost': {
        #         'n_estimators': [100, 200, 300],
        #         'max_depth': [3, 5, 7],
        #         'learning_rate': [0.01, 0.05, 0.1],
        #         'subsample': [0.8, 1.0],
        #         'colsample_bytree': [0.8, 1.0],
        #         'scale_pos_weight': [1, 2, 3]  
        #     }
        # }
        # 1param_grids = {
        #     
        #     # 'SVM': {
        #     #     'C': [0.1, 1, 10],
        #     #     'gamma': ['scale', 'auto', 0.01],
        #     #     'kernel': ['rbf', 'linear']
        #     # },
        #     'SVM': {
        #         'C': [0.1, 0.5, 1.0, 2.0, 5.0, 10.0],         
        #         'gamma': ['scale', 'auto', 0.01, 0.03, 0.1],
        #         # 'kernel': ['rbf', 'linear']  overfitting with linear  
        #         'kernel': ['rbf']                
        #     },
        # #    'SVM' : {
        # #         'C': [0.1, 1, 10, 50, 100],
        # #         'gamma': [0.001, 0.01, 0.1, 1, 'scale', 'auto'],
        # #         'kernel': ['rbf', 'linear', 'poly']
        # #         },
            
        #     'Decision Tree': {
        #         'max_depth': [5, 10, 15, None],
        #         'min_samples_split': [2, 5, 10],
        #         'min_samples_leaf': [1, 2, 4],
        #         'criterion': ['gini', 'entropy']
        #     },
        #     'Random Forest': {
        #         'n_estimators': [100, 200, 300],
        #         'max_depth': [10, 15, None],
        #         'min_samples_split': [2, 5],
        #         'min_samples_leaf': [1, 2],
        #         'max_features': ['sqrt', 'log2']
        #     },
        #     'XGBoost': {
        #         'n_estimators': [100, 200, 300],
        #         'max_depth': [3, 5, 7],
        #         'learning_rate': [0.01, 0.1, 0.3],
        #         'subsample': [0.8, 1.0],
        #         'colsample_bytree': [0.8, 1.0]
        #     }
        # }
        
        cv = RepeatedStratifiedKFold(n_splits=5, n_repeats=3, random_state=42)
        
        for name, model in self.models.items():
            print(f"\nTuning {name}...")
            grid_search = RandomizedSearchCV(
                model,
                param_grids[name],
                n_iter=12,
                cv=cv,
                scoring='f1_macro',
                n_jobs=-1,
                verbose=1,
                random_state=42
            )
            grid_search.fit(self.X_train, self.y_train)
            
            self.best_models[name] = grid_search.best_estimator_
            print(f" Best parameters for {name}: {grid_search.best_params_}")
            print(f" Best cross-validation F1 score: {grid_search.best_score_:.4f}")
        
        return self
    
    def train_and_evaluate_models(self, use_tuned=True):
        """
        Train and evaluate all models.
        
        Parameters:
        -----------
        use_tuned : bool
            Whether to use hyperparameter-tuned models
        """
        print("\n" + "="*80)
        print("TRAINING AND EVALUATING MODELS")
        print("="*80)
        
        models_to_use = self.best_models if use_tuned and self.best_models else self.models
        
        for name, model in models_to_use.items():
            print(f"\n{'='*40}")
            print(f" {name}")
            print(f"{'='*40}")
            
            # Train model
            print("Training...")
            if name == 'XGBoost':
                model.fit(
                    self.X_train,
                    self.y_train,
                    eval_set=[(self.X_test, self.y_test)],
                )
            else:
                model.fit(self.X_train, self.y_train)
            
            # Make predictions
            y_pred = model.predict(self.X_test)
            y_pred_proba = model.predict_proba(self.X_test)
            
            # Calculate metrics
            accuracy = accuracy_score(self.y_test, y_pred)
            precision = precision_score(self.y_test, y_pred, average='macro')
            recall = recall_score(self.y_test, y_pred, average='macro')
            f1 = f1_score(self.y_test, y_pred, average='macro')
            
            # Check for overfitting
            train_pred = model.predict(self.X_train)
            train_acc = accuracy_score(self.y_train, train_pred)
            print(f" Train Accuracy: {train_acc:.4f} | Test Accuracy: {accuracy:.4f}")
            overfit_gap = train_acc - accuracy
            print(f" Overfitting Gap: {overfit_gap:.4f}")
            
            # Calculate ROC AUC (multi-class)
            try:
                roc_auc = roc_auc_score(self.y_test, y_pred_proba, multi_class='ovr', average='macro')
            except:
                roc_auc = None
            
            # Store results
            self.results[name] = {
                'model': model,
                'y_pred': y_pred,
                'y_pred_proba': y_pred_proba,
                'accuracy': accuracy,
                'precision': precision,
                'recall': recall,
                'f1_score': f1,
                'roc_auc': roc_auc,
                'confusion_matrix': confusion_matrix(self.y_test, y_pred)
            }
            
            # Print results
            print(f"\nResults:")
            print(f" Accuracy: {accuracy:.4f}")
            print(f" Precision: {precision:.4f}")
            print(f" Recall: {recall:.4f}")
            print(f" F1 Score: {f1:.4f}")
            if roc_auc:
                print(f" ROC AUC: {roc_auc:.4f}")
            
            print(f"\nClassification Report:")
            target_names = [self.class_names[c] for c in self.present_classes]
            print(classification_report(self.y_test, y_pred, target_names=target_names))
        
        return self
    
    def perform_cross_validation(self):
        """Perform cross-validation for all models."""
        print("\n" + "="*80)
        print("CROSS-VALIDATION")
        print("="*80)
        
        cv = RepeatedStratifiedKFold(n_splits=5, n_repeats=3, random_state=42)
        models_to_use = self.best_models if self.best_models else self.models
        
        # grid_search = GridSearchCV(
            #     model, param_grids[name], cv=cv, 
            #     scoring='f1_macro', n_jobs=-1, verbose=1
            # )
        # Prepare full dataset
        X = self.data.drop(['Addiction_Level', 'Addiction_Class'], axis=1)
        y = self.data['Addiction_Class']
        
        cv_results = {}
        
        for name, model in models_to_use.items():
            print(f"\n{name}:")
            
            # Perform cross-validation for multiple metrics
            accuracy_scores = cross_val_score(model, X, y, cv=cv, scoring='accuracy', n_jobs=-1)
            precision_scores = cross_val_score(model, X, y, cv=cv, scoring='precision_macro', n_jobs=-1)
            recall_scores = cross_val_score(model, X, y, cv=cv, scoring='recall_macro', n_jobs=-1)
            f1_scores = cross_val_score(model, X, y, cv=cv, scoring='f1_macro', n_jobs=-1)
            
            cv_results[name] = {
                'accuracy': accuracy_scores,
                'precision': precision_scores,
                'recall': recall_scores,
                'f1_score': f1_scores
            }
            
            print(f" Accuracy: {accuracy_scores.mean():.4f} (+/- {accuracy_scores.std():.4f})")
            print(f" Precision: {precision_scores.mean():.4f} (+/- {precision_scores.std():.4f})")
            print(f" Recall: {recall_scores.mean():.4f} (+/- {recall_scores.std():.4f})")
            print(f" F1 Score: {f1_scores.mean():.4f} (+/- {f1_scores.std():.4f})")
        
        # Visualize cross-validation results
        self._plot_cv_results(cv_results)
        
        return self
    
    def _plot_cv_results(self, cv_results):
        """Plot cross-validation results."""
        metrics = ['accuracy', 'precision', 'recall', 'f1_score']
        fig, axes = plt.subplots(2, 2, figsize=(16, 12))
        axes = axes.flatten()
        
        for idx, metric in enumerate(metrics):
            data_to_plot = [cv_results[model][metric] for model in cv_results.keys()]
            
            bp = axes[idx].boxplot(data_to_plot, labels=cv_results.keys(), patch_artist=True)
            
            # Color the boxes
            colors = ['lightblue', 'lightgreen', 'lightcoral', 'lightyellow']
            for patch, color in zip(bp['boxes'], colors):
                patch.set_facecolor(color)
            
            axes[idx].set_ylabel(metric.replace('_', ' ').title())
            axes[idx].set_title(f'Cross-Validation {metric.replace("_", " ").title()}')
            axes[idx].grid(True, alpha=0.3)
            axes[idx].tick_params(axis='x', rotation=15)
        
        plt.tight_layout()
        plt.savefig(os.path.join(self.output_dir, 'cross_validation_results.png'),
                    dpi=300, bbox_inches='tight')
        plt.close()
        print(f"\n Saved: {os.path.join(self.output_dir, 'cross_validation_results.png')}")
    
    def plot_confusion_matrices(self):
        """Plot confusion matrices for all models."""
        print("\n" + "="*80)
        print("GENERATING CONFUSION MATRICES")
        print("="*80)
        
        n_models = len(self.results)
        fig, axes = plt.subplots(2, 2, figsize=(16, 14))
        axes = axes.flatten()
        
        for idx, (name, result) in enumerate(self.results.items()):
            cm = result['confusion_matrix']
            
            # Plot confusion matrix
            tick_labels = [self.class_names[c] for c in self.present_classes]
            sns.heatmap(cm, annot=True, fmt='d', cmap='Blues',
                        xticklabels=tick_labels,
                        yticklabels=tick_labels,
                        ax=axes[idx], cbar_kws={'label': 'Count'})
            
            axes[idx].set_title(f'{name}\nAccuracy: {result["accuracy"]:.4f}', fontsize=12, fontweight='bold')
            axes[idx].set_ylabel('True Label')
            axes[idx].set_xlabel('Predicted Label')
        
        plt.tight_layout()
        plt.savefig(os.path.join(self.output_dir, 'confusion_matrices', 'all_confusion_matrices.png'),
                    dpi=300, bbox_inches='tight')
        plt.close()
        print(f" Saved: {os.path.join(self.output_dir, 'confusion_matrices', 'all_confusion_matrices.png')}")
        
        # Save individual confusion matrices
        for name, result in self.results.items():
            cm = result['confusion_matrix']
            
            plt.figure(figsize=(8, 6))
            tick_labels = [self.class_names[c] for c in self.present_classes]
            sns.heatmap(cm, annot=True, fmt='d', cmap='Blues',
                        xticklabels=tick_labels,
                        yticklabels=tick_labels,
                        cbar_kws={'label': 'Count'})
            
            plt.title(f'{name} - Confusion Matrix\nAccuracy: {result["accuracy"]:.4f}',
                      fontsize=14, fontweight='bold')
            plt.ylabel('True Label')
            plt.xlabel('Predicted Label')
            plt.tight_layout()
            
            filename = f"{name.replace(' ', '_').lower()}_confusion_matrix.png"
            plt.savefig(os.path.join(self.output_dir, 'confusion_matrices', filename),
                        dpi=300, bbox_inches='tight')
            plt.close()
            print(f" Saved: {os.path.join(self.output_dir, 'confusion_matrices', filename)}")
        
        return self
    
    def plot_roc_curves(self):
        """Plot ROC curves for all models."""
        print("\n" + "="*80)
        print("GENERATING ROC CURVES")
        print("="*80)
        
        # Determine if binary or multi-class
        is_binary = len(self.present_classes) == 2
        
        # Plot ROC curve for each model
        for name, result in self.results.items():
            y_pred_proba = result['y_pred_proba']
            
            plt.figure(figsize=(10, 8))
            
            if is_binary:
                # Binary classification ROC
                fpr, tpr, _ = roc_curve(self.y_test, y_pred_proba[:, 1])
                roc_auc = roc_auc_score(self.y_test, y_pred_proba[:, 1])
                
                plt.plot(fpr, tpr, color='blue', lw=2,
                         label=f'ROC curve (AUC = {roc_auc:.3f})')
                plt.plot([0, 1], [0, 1], 'k--', lw=2, label='Random Classifier')
                plt.xlim([0.0, 1.0])
                plt.ylim([0.0, 1.05])
                plt.xlabel('False Positive Rate', fontsize=12)
                plt.ylabel('True Positive Rate', fontsize=12)
                plt.title(f'{name} - ROC Curve', fontsize=14, fontweight='bold')
                plt.legend(loc="lower right", fontsize=10)
                plt.grid(True, alpha=0.3)
            else:
                # Multi-class ROC (One-vs-Rest)
                y_test_bin = label_binarize(self.y_test, classes=self.present_classes)
                n_classes = len(self.present_classes)
                
                fpr = dict()
                tpr = dict()
                roc_auc_dict = dict()
                
                for i in range(n_classes):
                    fpr[i], tpr[i], _ = roc_curve(y_test_bin[:, i], y_pred_proba[:, i])
                    roc_auc_dict[i] = roc_auc_score(y_test_bin[:, i], y_pred_proba[:, i])
                
                colors = ['blue', 'orange', 'green']
                dynamic_class_names = [self.class_names[c] for c in self.present_classes]
                
                for i, color, class_name in zip(range(n_classes), colors, dynamic_class_names):
                    plt.plot(fpr[i], tpr[i], color=color, lw=2,
                             label=f'{class_name} (AUC = {roc_auc_dict[i]:.3f})')
                
                plt.plot([0, 1], [0, 1], 'k--', lw=2, label='Random Classifier')
                plt.xlim([0.0, 1.0])
                plt.ylim([0.0, 1.05])
                plt.xlabel('False Positive Rate', fontsize=12)
                plt.ylabel('True Positive Rate', fontsize=12)
                plt.title(f'{name} - ROC Curves (One-vs-Rest)', fontsize=14, fontweight='bold')
                plt.legend(loc="lower right", fontsize=10)
                plt.grid(True, alpha=0.3)
            
            plt.tight_layout()
            filename = f"{name.replace(' ', '_').lower()}_roc_curve.png"
            plt.savefig(os.path.join(self.output_dir, 'roc_curves', filename),
                        dpi=300, bbox_inches='tight')
            plt.close()
            print(f" Saved: {os.path.join(self.output_dir, 'roc_curves', filename)}")
        
        # Plot all ROC curves on one plot for comparison
        plt.figure(figsize=(10, 8))
        
        for name, result in self.results.items():
            y_pred_proba = result['y_pred_proba']
            
            if is_binary:
                fpr, tpr, _ = roc_curve(self.y_test, y_pred_proba[:, 1])
                auc = roc_auc_score(self.y_test, y_pred_proba[:, 1])
            else:
                y_test_bin = label_binarize(self.y_test, classes=self.present_classes)
                last_class_idx = len(self.present_classes) - 1
                fpr, tpr, _ = roc_curve(y_test_bin[:, last_class_idx], y_pred_proba[:, last_class_idx])
                auc = roc_auc_score(y_test_bin[:, last_class_idx], y_pred_proba[:, last_class_idx])
            
            plt.plot(fpr, tpr, lw=2, label=f'{name} (AUC = {auc:.3f})')
        
        plt.plot([0, 1], [0, 1], 'k--', lw=2, label='Random Classifier')
        plt.xlim([0.0, 1.0])
        plt.ylim([0.0, 1.05])
        plt.xlabel('False Positive Rate', fontsize=12)
        plt.ylabel('True Positive Rate', fontsize=12)
        
        if is_binary:
            plt.title('ROC Curves Comparison - All Models', fontsize=14, fontweight='bold')
        else:
            last_class_name = self.class_names[self.present_classes[-1]]
            plt.title(f'ROC Curves Comparison - {last_class_name} Addiction Class', fontsize=14, fontweight='bold')
        
        plt.legend(loc="lower right", fontsize=10)
        plt.grid(True, alpha=0.3)
        plt.tight_layout()
        plt.savefig(os.path.join(self.output_dir, 'roc_curves', 'all_models_roc_comparison.png'),
                    dpi=300, bbox_inches='tight')
        plt.close()
        print(f" Saved: {os.path.join(self.output_dir, 'roc_curves', 'all_models_roc_comparison.png')}")
        
        return self
    
    def plot_feature_importance(self):
        """Plot feature importance for tree-based models."""
        print("\n" + "="*80)
        print("GENERATING FEATURE IMPORTANCE PLOTS")
        print("="*80)
        
        # Models that support feature importance
        models_with_importance = ['Decision Tree', 'Random Forest', 'XGBoost']
        
        for name in models_with_importance:
            if name in self.results:
                model = self.results[name]['model']
                
                if hasattr(model, 'feature_importances_'):
                    importances = model.feature_importances_
                    
                    # Sort features by importance
                    indices = np.argsort(importances)[::-1]
                    
                    # Plot
                    plt.figure(figsize=(12, 8))
                    plt.title(f'{name} - Feature Importance', fontsize=14, fontweight='bold')
                    plt.bar(range(len(importances)), importances[indices], alpha=0.7, edgecolor='black')
                    plt.xticks(range(len(importances)),
                               [self.feature_names[i] for i in indices],
                               rotation=90, ha='right')
                    plt.ylabel('Importance', fontsize=12)
                    plt.xlabel('Features', fontsize=12)
                    plt.tight_layout()
                    
                    filename = f"{name.replace(' ', '_').lower()}_feature_importance.png"
                    plt.savefig(os.path.join(self.output_dir, 'feature_importance', filename),
                                dpi=300, bbox_inches='tight')
                    plt.close()
                    print(f" Saved: {os.path.join(self.output_dir, 'feature_importance', filename)}")
                    
                    # Print top 10 features
                    print(f"\n Top 10 features for {name}:")
                    for i in range(min(10, len(importances))):
                        idx = indices[i]
                        print(f" {i+1}. {self.feature_names[idx]}: {importances[idx]:.4f}")
        
        return self
    
    def save_results_summary(self):
        """Save a summary of all results to a text file."""
        print("\n" + "="*80)
        print("SAVING RESULTS SUMMARY")
        print("="*80)
        
        summary_path = os.path.join(self.output_dir, 'results_summary.txt')
        
        with open(summary_path, 'w') as f:
            f.write("="*80 + "\n")
            f.write("MACHINE LEARNING CLASSIFICATION RESULTS SUMMARY\n")
            f.write("Teen Phone Addiction Dataset\n")
            f.write("="*80 + "\n\n")
            
            f.write("MODELS EVALUATED:\n")
            f.write("-" * 80 + "\n")
            for name in self.results.keys():
                f.write(f" • {name}\n")
            
            f.write("\n" + "="*80 + "\n")
            f.write("PERFORMANCE METRICS\n")
            f.write("="*80 + "\n\n")
            
            # Create comparison table
            metrics_df = pd.DataFrame({
                'Model': list(self.results.keys()),
                'Accuracy': [result['accuracy'] for result in self.results.values()],
                'Precision': [result['precision'] for result in self.results.values()],
                'Recall': [result['recall'] for result in self.results.values()],
                'F1 Score': [result['f1_score'] for result in self.results.values()],
                'ROC AUC': [result['roc_auc'] if result['roc_auc'] else 'N/A' for result in self.results.values()]
            })
            
            f.write(metrics_df.to_string(index=False))
            f.write("\n\n")
            
            # Best model
            best_model_name = max(self.results.items(), key=lambda x: x[1]['f1_score'])[0]
            f.write("="*80 + "\n")
            f.write("BEST MODEL\n")
            f.write("="*80 + "\n")
            f.write(f"Based on F1 Score: {best_model_name}\n")
            f.write(f"F1 Score: {self.results[best_model_name]['f1_score']:.4f}\n")
            f.write(f"Accuracy: {self.results[best_model_name]['accuracy']:.4f}\n")
            
            f.write("\n" + "="*80 + "\n")
            f.write("DETAILED RESULTS FOR EACH MODEL\n")
            f.write("="*80 + "\n\n")
            
            for name, result in self.results.items():
                f.write("-" * 80 + "\n")
                f.write(f"{name}\n")
                f.write("-" * 80 + "\n")
                f.write(f"Accuracy: {result['accuracy']:.4f}\n")
                f.write(f"Precision: {result['precision']:.4f}\n")
                f.write(f"Recall: {result['recall']:.4f}\n")
                f.write(f"F1 Score: {result['f1_score']:.4f}\n")
                if result['roc_auc']:
                    f.write(f"ROC AUC: {result['roc_auc']:.4f}\n")
                f.write("\nConfusion Matrix:\n")
                f.write(str(result['confusion_matrix']))
                f.write("\n\n")
        
        print(f"Results summary saved to: {summary_path}")
        
        # Also save as CSV
        csv_path = os.path.join(self.output_dir, 'results_comparison.csv')
        metrics_df.to_csv(csv_path, index=False)
        print(f"Results comparison saved to: {csv_path}")
        
        return self
    
    def save_models(self):
        """Save trained models to disk."""
        print("\n" + "="*80)
        print("SAVING MODELS")
        print("="*80)
        
        for name, result in self.results.items():
            model = result['model']
            filename = f"{name.replace(' ', '_').lower()}_model.pkl"
            filepath = os.path.join(self.output_dir, 'models', filename)
            
            joblib.dump(model, filepath)
            print(f" Saved: {filepath}")
        
        return self
    
    def select_important_features(self, top_n=12):
        """Select top important features using Random Forest to reduce overfitting."""
        print("\n" + "="*80)
        print("FEATURE SELECTION USING RANDOM FOREST IMPORTANCE")
        print("="*80)
        
        # Train a Random Forest to get feature importances
        rf_temp = RandomForestClassifier(
            n_estimators=500,
            min_samples_split=30,
            min_samples_leaf=20,
            max_samples=0.75,
            max_features=0.25,
            random_state=42,
            n_jobs=-1,
            class_weight='balanced'
        )
        rf_temp.fit(self.X_train, self.y_train)
        
        # Get feature importances
        importances = rf_temp.feature_importances_
        importance_df = pd.DataFrame({
            'Feature': self.feature_names,
            'Importance': importances
        }).sort_values(by='Importance', ascending=False)
        print("Top 15 Most Important Features:")
        print(importance_df.head(15))
        
        # Select top N features
        selected_features = importance_df.head(top_n)['Feature'].tolist()
        print(f"\nSelected Top {top_n} Features:")
        print(selected_features)
        
        # Get indices of selected features
        selected_idx = [self.feature_names.index(f) for f in selected_features]
        
        # Apply selection
        self.X_train = self.X_train[:, selected_idx]
        self.X_test = self.X_test[:, selected_idx]
        
        # Update feature names
        self.feature_names = selected_features
        print(f"Feature selection completed. New shape → Train: {self.X_train.shape}, Test: {self.X_test.shape}")
        
        return self
    
    def run_pipeline(self):
        """Run the complete machine learning pipeline."""
        print("\n" + "="*80)
        print("STARTING MACHINE LEARNING PIPELINE")
        print("="*80)
        
        (self.load_data()
             .prepare_data()
             .select_important_features(top_n=12)
             .initialize_models()
             .perform_hyperparameter_tuning()
             .train_and_evaluate_models(use_tuned=True)
             .perform_cross_validation()
             .plot_confusion_matrices()
             .plot_roc_curves()
             .plot_feature_importance()
             .save_results_summary()
             .save_models())
        
        print("\n" + "="*80)
        print("MACHINE LEARNING PIPELINE COMPLETED SUCCESSFULLY!")
        print("="*80)
        
        # Print best model
        best_model_name = max(self.results.items(), key=lambda x: x[1]['f1_score'])[0]
        best_f1 = self.results[best_model_name]['f1_score']
        best_acc = self.results[best_model_name]['accuracy']
        
        print(f"\n🏆 Best Model: {best_model_name}")
        print(f" F1 Score: {best_f1:.4f}")
        print(f" Accuracy: {best_acc:.4f}")
        
        print(f"\n✓ All results saved to: {self.output_dir}/")
        
        return self

def main():
    """Main function to run the ML classification script."""
    # Configuration
    DATA_PATH = 'preprocessed_data.csv'
    OUTPUT_DIR = 'ml_results2'
    
    # Check if preprocessed data exists
    if not os.path.exists(DATA_PATH):
        print(f"Error: Preprocessed data not found at '{DATA_PATH}'")
        print("Please run 'python preprocessing.py' first to generate the preprocessed data.")
        return
    
    # Run ML pipeline
    classifier = MLClassifier(
        data_path=DATA_PATH,
        output_dir=OUTPUT_DIR
    )
    
    classifier.run_pipeline()
    
    print("\n✓ Machine learning classification complete!")

if __name__ == "__main__":
    main()